//
//  DeviceSettings.swift
//  UVCMate
//
//  Created by Itay Brenner on 8/7/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation

struct DeviceSettings: Codable {
    let exposureMode: Int
    let exposureTime: Float
    let gain: Float
    let brightness: Float
    let contrast: Float
    let saturation: Float
    let sharpness: Float
    let whiteBalanceAuto: Bool
    let whiteBalance: Float
    let powerline: Float
    let backlightCompensation: Float
    let zoom: Float
    let pan: Float
    let tilt: Float
    let focusAuto: Bool
    let focus: Float
    // Optional so that profiles saved by older versions still load
    var hue: Float? = nil
    var hueAuto: Bool? = nil
    var roll: Float? = nil
    var lowLight: Bool? = nil
}
