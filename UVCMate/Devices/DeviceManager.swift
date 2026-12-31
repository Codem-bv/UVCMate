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

    private var isMonitoring = false
    private var lossCheckTimer: Timer?

    /// Settings each camera had before sleep or unplugging, keyed by camera ID
    private var settingsToRestore: [String: DeviceSettings] = [:]

    @Published var devices: [CaptureDevice] = []

    @Published var selectedDevice: CaptureDevice? {
        willSet {
            if newValue != nil && selectedDevice != newValue {
                UserSettings.shared.lastSelectedDevice = newValue?.avDevice?.uniqueID
            }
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
                self?.devices.forEach { $0.controller?.set(settings) }
            }
        }
    }

    /// Remembers the current settings, including changes made since a profile was applied.
    /// Keeps an earlier copy that is still waiting to be restored.
    private func rememberSettings(of device: CaptureDevice) {
        guard let id = device.avDevice?.uniqueID, let controller = device.controller,
              settingsToRestore[id] == nil else {
            return
        }
        settingsToRestore[id] = controller.getSettings()
    }

    /// Cameras need a moment after waking or connecting, so try twice
    private func restoreLater(_ cameraID: String? = nil) {
        for (delay, isLast) in [(2.0, false), (6.0, true)] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.restoreSettings(cameraID, isLast: isLast)
            }
        }
    }

    private func restoreSettings(_ cameraID: String?, isLast: Bool) {
        for device in devices {
            guard let id = device.avDevice?.uniqueID, cameraID == nil || id == cameraID,
                  let settings = settingsToRestore[id] else {
                continue
            }
            if UserSettings.shared.keepProfileApplied {
                device.controller?.set(settings)
            }
            if isLast {
                settingsToRestore[id] = nil
            }
        }
    }

    @objc
    private func willSleep() {
        devices.forEach(rememberSettings)
    }

    @objc
    private func didWake() {
        restoreLater()
    }

    /// Catches resets that come without a notification
    private func checkForLostSettings() {
        guard UserSettings.shared.keepProfileApplied else { return }
        for device in devices {
            guard let controller = device.controller else { continue }
            // Taken first, because the check replaces cached values with the camera's
            let current = controller.getSettings()
            if controller.settingsWereLost() {
                controller.set(current)
            }
        }
    }

    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true

        for name in [NSWorkspace.willSleepNotification, NSWorkspace.screensDidSleepNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(willSleep),
                                                              name: name, object: nil)
        }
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
        restoreLater(device.uniqueID)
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

        rememberSettings(of: devices[index])
        devices.remove(at: index)
        if device.uniqueID == selectedDevice?.avDevice?.uniqueID {
            // Keeps lastSelectedDevice, so the camera is selected again when it returns
            selectedDevice = nil
        }
    }
}
