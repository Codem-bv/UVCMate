//
//  IntCaptureDeviceProperty.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/24/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import Combine
import UVC

final class NumberCaptureDeviceProperty: ObservableObject {
    private let control: UVCIntControl

    var sliderValue: Float {
        get {
            return Float(control.current)
        }
        set {
            if sliderValue != newValue {
                objectWillChange.send()
                control.current = Int(newValue)
            }
        }
    }

    let isCapable: Bool
    let minimum: Float
    let maximum: Float
    let resolution: Float

    init(_ control: UVCIntControl) {
        self.control = control
        isCapable = control.isCapable
        minimum = Float(control.minimum)
        maximum = Float(control.maximum)
        resolution = Float(control.resolution)
    }

    /// Reads the value from the camera
    func update() {
        control.refresh()
        objectWillChange.send()
    }
}
