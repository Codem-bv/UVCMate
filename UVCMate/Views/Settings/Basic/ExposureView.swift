//
//  ExposureView.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/21/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import SwiftUI
import UVC

struct ExposureView: View {
    @ObservedObject var exposureMode: BitmapCaptureDeviceProperty
    @ObservedObject var exposureTime: NumberCaptureDeviceProperty
    @ObservedObject var gain: NumberCaptureDeviceProperty
    @ObservedObject var lowLight: BoolCaptureDeviceProperty

    var auto: Binding<Bool> {
        Binding(get: {
            exposureMode.selected == .aperturePriority || exposureMode.selected == .auto
        }, set: { auto in
            withAnimation {
                exposureMode.selected = auto ? exposureMode.autoMode : .manual
            }
        })
    }

    init(controller: DeviceController) {
        self.exposureTime = controller.exposureTime
        self.exposureMode = controller.exposureMode
        self.gain = controller.gain
        self.lowLight = controller.lowLight
    }

    var body: some View {
        GenericControl(value: $exposureTime.sliderValue,
                       step: exposureTime.resolution,
                       range: exposureTime.minimum...exposureTime.maximum,
                       title: "Exposure",
                       imageName: "clock",
                       auto: auto)

        if auto.wrappedValue && lowLight.isCapable {
            SectionView {
                SectionTitle(title: "Low-Light Compensation",
                             image: Image(systemName: "moon.stars")) {
                    Toggle(isOn: $lowLight.isEnabled)
                }
            }
            .help("Lets the camera lower the frame rate to get a brighter picture")
        }

        if !auto.wrappedValue && gain.isCapable {
            GenericControl(value: $gain.sliderValue,
                           step: gain.resolution,
                           range: gain.minimum...gain.maximum,
                           title: "Gain",
                           imageName: "dial.min",
                           auto: nil)
        }
    }
}
