//
//  PanTiltView.swift
//  UVCMate
//
//  Created by Itay Brenner on 9/7/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct PanTiltView: View {
    @ObservedObject var panTiltAbsolute: MultipleCaptureDeviceProperty

    init(controller: DeviceController) {
        self.panTiltAbsolute = controller.panTiltAbsolute
    }

    var body: some View {
        GenericControl(value: $panTiltAbsolute.sliderValue1,
                       step: panTiltAbsolute.resolution1,
                       range: panTiltAbsolute.minimum1...panTiltAbsolute.maximum1,
                       title: "Tilt",
                       imageName: "arrow.up.and.down",
                       auto: nil)
        GenericControl(value: $panTiltAbsolute.sliderValue2,
                       step: panTiltAbsolute.resolution2,
                       range: panTiltAbsolute.minimum2...panTiltAbsolute.maximum2,
                       title: "Pan",
                       imageName: "arrow.left.and.right",
                       auto: nil)
    }
}
