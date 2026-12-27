//
//  UVCDeviceProperties.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/21/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation

public final class UVCDeviceProperties {
    public let exposureMode: UVCBitmapControl
    public let exposurePriority: UVCBoolControl
    public let exposureTime: UVCIntControl
    public let focusAbsolute: UVCIntControl
    public let focusAuto: UVCBoolControl
    public let zoomAbsolute: UVCIntControl
    public let panTiltAbsolute: UVCMultipleIntControl
    public let rollAbsolute: UVCIntControl

    public let backlightCompensation: UVCIntControl
    public let brightness: UVCIntControl
    public let contrast: UVCIntControl
    public let gain: UVCIntControl
    public let powerLineFrequency: UVCIntControl
    public let hue: UVCIntControl
    public let hueAuto: UVCBoolControl
    public let saturation: UVCIntControl
    public let sharpness: UVCIntControl
    public let whiteBalance: UVCIntControl
    public let whiteBalanceAuto: UVCBoolControl

    init(_ device: USBDevice) {
        let interface = device.interface
        let camerTerminalId = device.descriptor.cameraTerminalID
        let processingUnitId = device.descriptor.processingUnitID
        let interfaceId = device.descriptor.interfaceID

        exposureMode = UVCBitmapControl(interface, 1, UVCCameraTerminal.aeMode, camerTerminalId, interfaceId)
        exposurePriority = UVCBoolControl(interface, 1, UVCCameraTerminal.aePriority, camerTerminalId, interfaceId)
        exposureTime = UVCIntControl(interface, 4, UVCCameraTerminal.exposureTimeAbsolute, camerTerminalId, interfaceId)
        focusAbsolute = UVCIntControl(interface, 2, UVCCameraTerminal.focusAbsolute, camerTerminalId, interfaceId)
        focusAuto = UVCBoolControl(interface, 1, UVCCameraTerminal.focusAuto, camerTerminalId, interfaceId)
        zoomAbsolute = UVCIntControl(interface, 2, UVCCameraTerminal.zoomAbsolute, camerTerminalId, interfaceId)
        panTiltAbsolute = UVCMultipleIntControl(interface, 8, UVCCameraTerminal.pantiltAbsolute,
                                                camerTerminalId, interfaceId)
        rollAbsolute = UVCIntControl(interface, 2, UVCCameraTerminal.rollAbsolute, camerTerminalId, interfaceId)

        backlightCompensation = UVCIntControl(interface, 2, UVCProcessingUnit.backlightCompensation,
                                              processingUnitId, interfaceId)
        brightness = UVCIntControl(interface, 2, UVCProcessingUnit.brightness, processingUnitId, interfaceId)
        contrast = UVCIntControl(interface, 2, UVCProcessingUnit.contrast, processingUnitId, interfaceId)
        gain = UVCIntControl(interface, 2, UVCProcessingUnit.gain, processingUnitId, interfaceId)
        powerLineFrequency = UVCIntControl(interface, 1, UVCProcessingUnit.powerLineFrequency,
                                           processingUnitId, interfaceId)
        hue = UVCIntControl(interface, 2, UVCProcessingUnit.hue, processingUnitId, interfaceId)
        hueAuto = UVCBoolControl(interface, 1, UVCProcessingUnit.hueAuto, processingUnitId, interfaceId)
        saturation = UVCIntControl(interface, 2, UVCProcessingUnit.saturation, processingUnitId, interfaceId)
        sharpness = UVCIntControl(interface, 2, UVCProcessingUnit.sharpness, processingUnitId, interfaceId)
        whiteBalance = UVCIntControl(interface, 2, UVCProcessingUnit.whiteBalanceTemperature,
                                     processingUnitId, interfaceId)
        whiteBalanceAuto = UVCBoolControl(interface, 1, UVCProcessingUnit.whiteBalanceTemperatureAuto,
                                          processingUnitId, interfaceId)
    }
}
