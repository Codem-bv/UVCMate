//
//  UserSettings.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/25/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import Combine
import ServiceManagement

final class UserSettings: ObservableObject {
    static let shared = UserSettings()

    @Published var openAtLogin: Bool {
        didSet {
            let service = SMAppService.mainApp
            guard openAtLogin != (service.status == .enabled) else { return }
            do {
                if openAtLogin {
                    try service.register()
                } else {
                    try service.unregister()
                }
            } catch {
                print("Login item: \(error)")
                openAtLogin = service.status == .enabled
            }
        }
    }

    @Published var readRate: RefreshSettingsRate {
        didSet {
            UserDefaults.standard.set(readRate.rawValue, forKey: "readRate")
        }
    }

    @Published var writeRate: RefreshSettingsRate {
        didSet {
            UserDefaults.standard.set(writeRate.rawValue, forKey: "writeRate")
        }
    }

    @Published var lastSelectedDevice: String? {
        didSet {
            UserDefaults.standard.set(lastSelectedDevice, forKey: "lastDevice")
        }
    }

    /// Name of the profile applied when the app starts, nil for none
    @Published var startupProfileName: String? {
        didSet {
            UserDefaults.standard.set(startupProfileName, forKey: "startupProfile")
        }
    }

    /// Reapplies the last applied profile when a camera loses its settings
    @Published var keepProfileApplied: Bool {
        didSet {
            UserDefaults.standard.set(keepProfileApplied, forKey: "keepProfileApplied")
        }
    }

    @Published var previewQuality: PreviewQuality {
        didSet {
            UserDefaults.standard.set(previewQuality.rawValue, forKey: "previewQuality")
        }
    }

    @Published var cameraPreviewSize: PreviewSizeSettings {
        didSet {
            UserDefaults.standard.set(cameraPreviewSize.rawValue, forKey: "cameraPreviewSize")
        }
    }

    @Published var mirrorPreview: Bool {
        didSet {
            UserDefaults.standard.set(mirrorPreview, forKey: "mirrorPreview")
        }
    }

    private init() {
        openAtLogin = SMAppService.mainApp.status == .enabled
        readRate = RefreshSettingsRate(rawValue: UserDefaults.standard.double(forKey: "readRate")) ?? .disabled
        writeRate = RefreshSettingsRate(rawValue: UserDefaults.standard.double(forKey: "writeRate")) ?? .disabled
        lastSelectedDevice = UserDefaults.standard.string(forKey: "lastDevice")
        cameraPreviewSize = PreviewSizeSettings(
            rawValue: UserDefaults.standard.double(forKey: "cameraPreviewSize")
        ) ?? .small
        mirrorPreview = UserDefaults.standard.bool(forKey: "mirrorPreview")
        previewQuality = PreviewQuality(rawValue: UserDefaults.standard.integer(forKey: "previewQuality"))
            ?? .automatic
        startupProfileName = UserDefaults.standard.string(forKey: "startupProfile")
        keepProfileApplied = UserDefaults.standard.object(forKey: "keepProfileApplied") as? Bool ?? true
    }
}
