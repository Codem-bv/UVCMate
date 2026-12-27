//
//  DeviceManager.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/19/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Combine
import Foundation
import AVFoundation
import Cocoa

final class DevicesManager: ObservableObject {
    static let shared = DevicesManager()

    private let deviceMonitor = DeviceMonitor()

    private var isMonitoring = false
    private var lossCheckTimer: Timer?

    /// Profile name last applied to each camera, keyed by camera ID
    @Published private(set) var appliedProfiles: [String: String] = [:]

    @Published var devices: [CaptureDevice] = []

    @Published var selectedDevice: CaptureDevice? {
        willSet {
            if newValue != nil && selectedDevice != newValue {
                UserSettings.shared.lastSelectedDevice = newValue?.avDevice?.uniqueID
            }
            deviceMonitor.updateDevice(newValue)
        }
    }

    private init() {
        let external: AVCaptureDevice.DeviceType
        if #available(macOS 14.0, *) {
            external = .external
        } else {
            external = .externalUnknown
        }
        let session = AVCaptureDevice.DiscoverySession(deviceTypes: [external, .builtInWideAngleCamera],
                                                                mediaType: nil,
                                                                position: .unspecified)
        devices = session.devices.map({ (device) -> CaptureDevice in
            CaptureDevice(avDevice: device)
        })

        if let deviceId = UserSettings.shared.lastSelectedDevice {
            selectedDevice = devices.first { (device) -> Bool in
                device.avDevice?.uniqueID == deviceId
            }
        }
        selectedDevice = selectedDevice ?? devices.first { $0.controller != nil }
        // Property observers do not run inside init, so tell the sync timers here
        deviceMonitor.updateDevice(selectedDevice)
    }

    /// Applies the chosen profile to every supported camera.
    /// Repeated because a camera may not respond yet right after login.
    func applyStartupProfile() {
        for delay in [1.0, 5.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let name = UserSettings.shared.startupProfileName,
                      let settings = ProfileManager.shared.profiles.first(where: { $0.name == name })?.settings else {
                    return
                }
                self?.devices.forEach { self?.apply(settings, named: name, to: $0) }
            }
        }
    }

    /// Applies settings and remembers the profile. A nil name forgets it.
    func apply(_ settings: DeviceSettings, named name: String?, to device: CaptureDevice) {
        guard let id = device.avDevice?.uniqueID, let controller = device.controller else {
            return
        }
        controller.set(settings)
        appliedProfiles[id] = name
    }

    func renameApplied(_ oldName: String, to newName: String) {
        for (id, name) in appliedProfiles where name == oldName {
            appliedProfiles[id] = newName
        }
    }

    func remember(_ name: String?, for device: CaptureDevice) {
        if let id = device.avDevice?.uniqueID {
            appliedProfiles[id] = name
        }
    }

    private func reapply(to device: CaptureDevice) {
        guard UserSettings.shared.keepProfileApplied,
              let id = device.avDevice?.uniqueID,
              let name = appliedProfiles[id],
              let settings = ProfileManager.shared.profiles.first(where: { $0.name == name })?.settings else {
            return
        }
        device.controller?.set(settings)
    }

    /// Cameras need a moment after waking or connecting, so try twice
    private func reapplyLater(_ cameraID: String? = nil) {
        for delay in [2.0, 6.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self = self else { return }
                for device in self.devices where cameraID == nil || device.avDevice?.uniqueID == cameraID {
                    self.reapply(to: device)
                }
            }
        }
    }

    @objc
    private func didWake() {
        reapplyLater()
    }

    /// Catches resets that come without a notification
    private func checkForLostSettings() {
        guard UserSettings.shared.keepProfileApplied else { return }
        for device in devices {
            if let id = device.avDevice?.uniqueID, appliedProfiles[id] != nil,
               device.controller?.settingsWereLost() == true {
                reapply(to: device)
            }
        }
    }

    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true

        for name in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(didWake),
                                                              name: name, object: nil)
        }
        lossCheckTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            self?.checkForLostSettings()
        }

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceAdded(notif:)),
                                               name: NSNotification.Name.AVCaptureDeviceWasConnected,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceRemoved(notif:)),
                                               name: NSNotification.Name.AVCaptureDeviceWasDisconnected,
                                               object: nil)
    }

    @objc
    func deviceAdded(notif: NSNotification) {
        // Published properties must only change on the main thread
        guard Thread.isMainThread else {
            DispatchQueue.main.async { self.deviceAdded(notif: notif) }
            return
        }

        guard let device = notif.object as? AVCaptureDevice else {
            return
        }

        guard !devices.contains(where: { $0.avDevice == device }) else {
            return
        }
        let added = CaptureDevice(avDevice: device)
        devices.append(added)
        let isPreferred = device.uniqueID == UserSettings.shared.lastSelectedDevice
        if isPreferred || (selectedDevice == nil && added.controller != nil) {
            selectedDevice = added
        }
        reapplyLater(device.uniqueID)
    }

    @objc
    func deviceRemoved(notif: NSNotification) {
        // Published properties must only change on the main thread
        guard Thread.isMainThread else {
            DispatchQueue.main.async { self.deviceRemoved(notif: notif) }
            return
        }

        guard let device = notif.object as? AVCaptureDevice else {
            return
        }

        guard let index = devices.firstIndex(where: { $0.avDevice == device }) else {
            return
        }

        devices.remove(at: index)
        if device.uniqueID == selectedDevice?.avDevice?.uniqueID {
            // Keeps lastSelectedDevice, so the camera is selected again when it returns
            selectedDevice = nil
        }
    }
}
