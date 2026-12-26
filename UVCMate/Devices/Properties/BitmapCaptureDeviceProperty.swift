//
//  BitmapCaptureDeviceProperty.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/21/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import UVC

final class BitmapCaptureDeviceProperty: ObservableObject {
    private let control: UVCBitmapControl
    let isCapable: Bool
    var autoMode: UVCBitmapControl.BitmapValue { control.autoMode }

    var selected: UVCBitmapControl.BitmapValue {
        get {
            return control.current
        }
        set {
            objectWillChange.send()
            control.current = newValue
        }
    }

    init(_ control: UVCBitmapControl) {
        self.control = control
        isCapable = control.isCapable
    }
}
