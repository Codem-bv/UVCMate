//
//  CaptureDevice.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/21/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import AVFoundation
import Combine
import UVC

final class CaptureDevice: Hashable, ObservableObject {
    let name: String
    let avDevice: AVCaptureDevice?
    private let uvcDevice: UVCDevice?
    let controller: DeviceController?

    init(avDevice: AVCaptureDevice) {
        self.avDevice = avDevice
        self.name = avDevice.localizedName
        self.uvcDevice = try? UVCDevice(device: avDevice)
        self.controller = DeviceController(properties: uvcDevice?.properties)
    }

    static func == (lhs: CaptureDevice, rhs: CaptureDevice) -> Bool {
        return lhs.avDevice == rhs.avDevice
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(avDevice)
    }

    /// Updates the values the camera changes by itself while in auto mode
    func readAutoValues() {
        guard let controller = controller else {
            return
        }

        let mode = controller.exposureMode.selected
        if controller.exposureTime.isCapable && mode != .manual && mode != .shutterPriority {
            controller.exposureTime.update()
        }
        if controller.whiteBalance.isCapable && controller.whiteBalanceAuto.isEnabled {
            controller.whiteBalance.update()
        }
        if controller.focusAbsolute.isCapable && controller.focusAuto.isEnabled {
            controller.focusAbsolute.update()
        }
    }
}
