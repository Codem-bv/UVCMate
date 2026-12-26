//
//  NewSliderView.swift
//  UVCMate
//
//  Created by Itay Brenner on 17/6/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct Slider: View {
    @Binding var value: Float
    let step: Float
    let sliderRange: ClosedRange<Float>

    init(value: Binding<Float>, step: Float, sliderRange: ClosedRange<Float>) {
        _value = value
        self.step = step
        self.sliderRange = sliderRange
    }

    var body: some View {
        // Snapping is done here because a native stepped slider draws a tick mark per step
        let snapped = Binding<Float>(get: { value }, set: { newValue in
            let size = max(step, 1)
            let lower = sliderRange.lowerBound
            value = lower + ((newValue - lower) / size).rounded() * size
        })
        // A native slider needs a range that is not empty
        let upper = max(sliderRange.upperBound, sliderRange.lowerBound + 1)
        SwiftUI.Slider(value: snapped, in: sliderRange.lowerBound...upper)
            .controlSize(.regular)
    }
}
