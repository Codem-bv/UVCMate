//
//  DeviceController.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/23/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import Combine
import UVC

final class DeviceController: ObservableObject {
    // Exposure
    lazy var exposureMode = BitmapCaptureDeviceProperty(properties.exposureMode)
    lazy var exposureTime = NumberCaptureDeviceProperty(properties.exposureTime)
    lazy var gain = NumberCaptureDeviceProperty(properties.gain)
    lazy var lowLight = BoolCaptureDeviceProperty(properties.exposurePriority)

    // Image
    lazy var brightness = NumberCaptureDeviceProperty(properties.brightness)
    lazy var contrast = NumberCaptureDeviceProperty(properties.contrast)
    lazy var saturation = NumberCaptureDeviceProperty(properties.saturation)
    lazy var sharpness = NumberCaptureDeviceProperty(properties.sharpness)
    lazy var hue = NumberCaptureDeviceProperty(properties.hue)
    lazy var hueAuto = BoolCaptureDeviceProperty(properties.hueAuto)

    // WhiteBalance
    lazy var whiteBalanceAuto = BoolCaptureDeviceProperty(properties.whiteBalanceAuto)
    lazy var whiteBalance = NumberCaptureDeviceProperty(properties.whiteBalance)

    // PowerLine
    lazy var powerLineFrequency = NumberCaptureDeviceProperty(properties.powerLineFrequency)

    // Backlight Compensation
    lazy var backlightCompensation = NumberCaptureDeviceProperty(properties.backlightCompensation)

    // Orientation
    lazy var zoomAbsolute = NumberCaptureDeviceProperty(properties.zoomAbsolute)
    lazy var panTiltAbsolute = MultipleCaptureDeviceProperty(properties.panTiltAbsolute)
    lazy var rollAbsolute = NumberCaptureDeviceProperty(properties.rollAbsolute)

    // Focus
    lazy var focusAuto = BoolCaptureDeviceProperty(properties.focusAuto)
    lazy var focusAbsolute = NumberCaptureDeviceProperty(properties.focusAbsolute)

    private let properties: UVCDeviceProperties

    init?(properties: UVCDeviceProperties?) {
        guard let properties = properties else {
            return nil
        }
        self.properties = properties
    }

    /// Sends every value to the camera, even if it matches the cached one.
    /// Auto/manual modes go first so that manual values are accepted.
    func apply(_ s: DeviceSettings) {
        let p = properties
        func send(_ control: UVCIntControl, _ value: Float) {
            if control.isCapable { control.current = Int(value) }
        }

        let mode = UVCBitmapControl.BitmapValue(rawValue: s.exposureMode)
        if p.exposureMode.isCapable, let mode = mode { p.exposureMode.current = mode }
        if p.whiteBalanceAuto.isCapable { p.whiteBalanceAuto.isEnabled = s.whiteBalanceAuto }
        if p.focusAuto.isCapable { p.focusAuto.isEnabled = s.focusAuto }
        if p.hueAuto.isCapable, let auto = s.hueAuto { p.hueAuto.isEnabled = auto }
        if s.hueAuto != true, let hue = s.hue { send(p.hue, hue) }
        if let roll = s.roll { send(p.rollAbsolute, roll) }

        if p.exposurePriority.isCapable, let lowLight = s.lowLight { p.exposurePriority.isEnabled = lowLight }

        if mode == .manual || mode == .shutterPriority { send(p.exposureTime, s.exposureTime) }
        if !s.whiteBalanceAuto { send(p.whiteBalance, s.whiteBalance) }
        if !s.focusAuto { send(p.focusAbsolute, s.focus) }

        send(p.gain, s.gain)
        send(p.brightness, s.brightness)
        send(p.contrast, s.contrast)
        send(p.saturation, s.saturation)
        send(p.sharpness, s.sharpness)
        send(p.powerLineFrequency, s.powerline)
        send(p.backlightCompensation, s.backlightCompensation)
        send(p.zoomAbsolute, s.zoom)

        if p.panTiltAbsolute.isCapable {
            p.panTiltAbsolute.current1 = Int(s.pan)
            p.panTiltAbsolute.current2 = Int(s.tilt)
        }

        refreshViews()
    }

    private func refreshViews() {
        exposureMode.objectWillChange.send()
        lowLight.objectWillChange.send()
        whiteBalanceAuto.objectWillChange.send()
        focusAuto.objectWillChange.send()
        hueAuto.objectWillChange.send()
        hue.objectWillChange.send()
        rollAbsolute.objectWillChange.send()
        [exposureTime, whiteBalance, focusAbsolute, gain, brightness, contrast, saturation,
         sharpness, powerLineFrequency, backlightCompensation, zoomAbsolute]
            .forEach { $0.objectWillChange.send() }
        panTiltAbsolute.objectWillChange.send()
    }

    func getSettings() -> DeviceSettings {
        return DeviceSettings(exposureMode: self.exposureMode.selected.rawValue,
                              exposureTime: self.exposureTime.sliderValue,
                              gain: self.gain.sliderValue,
                              brightness: self.brightness.sliderValue,
                              contrast: self.contrast.sliderValue,
                              saturation: self.saturation.sliderValue,
                              sharpness: self.sharpness.sliderValue,
                              whiteBalanceAuto: self.whiteBalanceAuto.isEnabled,
                              whiteBalance: self.whiteBalance.sliderValue,
                              powerline: self.powerLineFrequency.sliderValue,
                              backlightCompensation: self.backlightCompensation.sliderValue,
                              zoom: self.zoomAbsolute.sliderValue,
                              pan: self.panTiltAbsolute.sliderValue1,
                              tilt: self.panTiltAbsolute.sliderValue2,
                              focusAuto: self.focusAuto.isEnabled,
                              focus: self.focusAbsolute.sliderValue,
                              hue: self.hue.sliderValue,
                              hueAuto: self.hueAuto.isEnabled,
                              roll: self.rollAbsolute.sliderValue,
                              lowLight: self.lowLight.isEnabled)
    }

    /// True when the camera no longer holds the values last sent to it.
    /// Only values the camera never changes by itself are compared.
    func settingsWereLost() -> Bool {
        var controls = [properties.brightness, properties.contrast, properties.saturation,
                        properties.sharpness, properties.zoomAbsolute]
        if exposureMode.selected == .manual { controls.append(properties.exposureTime) }
        if !whiteBalanceAuto.isEnabled { controls.append(properties.whiteBalance) }
        if !focusAuto.isEnabled { controls.append(properties.focusAbsolute) }
        return controls.contains { control in
            guard control.isCapable else { return false }
            let expected = control.current
            control.refresh()
            return control.current != expected
        }
    }

    /// Turning auto off makes the camera return to the last value set by hand, however old.
    /// Starts from its neutral default instead, unless it reports the value auto was using.
    func setWhiteBalanceAuto(_ isAuto: Bool) {
        whiteBalanceAuto.isEnabled = isAuto

        let neutral = whiteBalance.defaultValue
        if !isAuto && !whiteBalanceAuto.isEnabled && !whiteBalance.isReportedInAuto
            && neutral >= whiteBalance.minimum && neutral <= whiteBalance.maximum {
            whiteBalance.sliderValue = neutral
        }
    }

    func set(_ deviceSettings: DeviceSettings) {
        apply(deviceSettings)
    }

    func resetDefault() {
        let p = properties
        apply(DeviceSettings(exposureMode: p.exposureMode.defaultValue.rawValue,
                             exposureTime: Float(p.exposureTime.defaultValue),
                             gain: Float(p.gain.defaultValue),
                             brightness: Float(p.brightness.defaultValue),
                             contrast: Float(p.contrast.defaultValue),
                             saturation: Float(p.saturation.defaultValue),
                             sharpness: Float(p.sharpness.defaultValue),
                             whiteBalanceAuto: p.whiteBalanceAuto.defaultValue,
                             whiteBalance: Float(p.whiteBalance.defaultValue),
                             powerline: Float(p.powerLineFrequency.defaultValue),
                             backlightCompensation: Float(p.backlightCompensation.defaultValue),
                             zoom: Float(p.zoomAbsolute.defaultValue),
                             pan: Float(p.panTiltAbsolute.defaultValue1),
                             tilt: Float(p.panTiltAbsolute.defaultValue2),
                             focusAuto: p.focusAuto.defaultValue,
                             focus: Float(p.focusAbsolute.defaultValue),
                             hue: Float(p.hue.defaultValue),
                             hueAuto: p.hueAuto.defaultValue,
                             roll: Float(p.rollAbsolute.defaultValue),
                             lowLight: p.exposurePriority.defaultValue))
    }
}
