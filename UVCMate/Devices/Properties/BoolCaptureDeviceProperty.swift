//
//  BoolCaptureDeviceProperty.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/24/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import UVC

final class BoolCaptureDeviceProperty: ObservableObject {
    private let control: UVCBoolControl
    let isCapable: Bool

    var isEnabled: Bool {
        get {
            return control.isEnabled
        }
        set {
            if newValue != isEnabled {
                objectWillChange.send()
                control.isEnabled = newValue
            }
        }
    }

    init(_ control: UVCBoolControl) {
        self.control = control
        isCapable = control.isCapable
    }
}
