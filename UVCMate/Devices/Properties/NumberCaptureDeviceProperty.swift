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
    let defaultValue: Float

    /// True once a reading has changed by itself. Many cameras never report the value
    /// they use in auto mode, and keep returning the last one set by hand.
    private(set) var isReportedInAuto = false

    init(_ control: UVCIntControl) {
        self.control = control
        isCapable = control.isCapable
        minimum = Float(control.minimum)
        maximum = Float(control.maximum)
        resolution = Float(control.resolution)
        defaultValue = Float(control.defaultValue)
    }

    /// Reads the value from the camera
    func update() {
        let previous = control.current
        control.refresh()
        if control.current != previous {
            isReportedInAuto = true
        }
        objectWillChange.send()
    }
}
