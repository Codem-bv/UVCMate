//
//  WhiteBalanceView.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/24/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import SwiftUI

struct WhiteBalanceView: View {
    @ObservedObject var whiteBalanceAuto: BoolCaptureDeviceProperty
    @ObservedObject var whiteBalance: NumberCaptureDeviceProperty
    private let controller: DeviceController

    private var auto: Binding<Bool> {
        Binding(get: { whiteBalanceAuto.isEnabled },
                set: { controller.setWhiteBalanceAuto($0) })
    }

    init(controller: DeviceController) {
        self.controller = controller
        self.whiteBalanceAuto = controller.whiteBalanceAuto
        self.whiteBalance = controller.whiteBalance
    }

    var body: some View {
        GenericControl(value: $whiteBalance.sliderValue,
                       step: whiteBalance.resolution,
                       range: whiteBalance.minimum...whiteBalance.maximum,
                       title: "White Balance",
                       imageName: "slider.horizontal.3",
                       auto: auto)
    }
}
