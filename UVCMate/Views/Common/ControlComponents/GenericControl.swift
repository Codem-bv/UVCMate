//
//  GenericControl.swift
//  UVCMate
//
//  Created by Itay Brenner on 8/7/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI
import AppKit

struct GenericControl: View {
    @Binding var value: Float
    @Binding var auto: Bool
    let step: Float
    let range: ClosedRange<Float>

    let title: String
    let imageName: String
    let hasAuto: Bool

    init(value: Binding<Float>,
         step: Float,
         range: ClosedRange<Float>,
         title: String,
         imageName: String,
         auto: Binding<Bool>?) {
        self._value = value
        self.step = step
        self.range = range
        self.title = title
        self.imageName = imageName
        self.hasAuto = auto != nil
        self._auto = auto ?? .constant(false)
    }

    var body: some View {
        SectionView {
            HStack {
                Text(title)
                Spacer()
                if hasAuto {
                    AutoCheckbox(isOn: $auto)
                }
                Text("\(percentage)%")
                    .monospacedDigit()
                    .frame(width: 40, alignment: .trailing)
            }
            .foregroundColor(.secondary)

            HStack(spacing: 8) {
                image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                Slider(value: $value, step: step, sliderRange: range)
                    .disabled(auto)
                    .accessibilityLabel(title)
            }
        }
    }

    private var percentage: Int {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return Int((min(max((value - range.lowerBound) / span, 0), 1) * 100).rounded())
    }

    private func image(_ name: String) -> Image {
        if let image = NSImage.init(systemSymbolName: name, accessibilityDescription: nil) {
            return Image(nsImage: image)
        }
        return Image(name)
    }
}
