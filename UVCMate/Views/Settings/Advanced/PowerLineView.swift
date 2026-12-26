//
//  PowerLineView.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/24/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import SwiftUI

struct PowerLineView: View {
    @ObservedObject var powerLineFrequency: NumberCaptureDeviceProperty

    init(controller: DeviceController) {
        self.powerLineFrequency = controller.powerLineFrequency
    }

    var body: some View {
        SectionView {
            SectionTitle(title: "Antibanding",
                         image: Image(systemName: "bolt"))

            Picker(selection: $powerLineFrequency.sliderValue, label: Text("Antibanding")) {
                Text("Disabled").tag(0 as Float)
                Text("50 Hz").tag(1 as Float)
                Text("60 Hz").tag(2 as Float)
                Text("Auto").tag(3 as Float)
            }
            .disabled(!powerLineFrequency.isCapable)
            .pickerStyle(.segmented)
            .labelsHidden()
        }
    }
}
