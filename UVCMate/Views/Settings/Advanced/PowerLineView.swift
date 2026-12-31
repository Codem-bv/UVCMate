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
            SectionTitle(title: "Anti-Flicker",
                         image: Image(systemName: "bolt"))

            FullWidthSegments(selection: $powerLineFrequency.sliderValue,
                              options: [(0, "Off"), (1, "50 Hz"), (2, "60 Hz"), (3, "Auto")])
                .accessibilityLabel("Anti-Flicker")
        }
    }
}

/// SwiftUI's segmented picker does not stretch on macOS, so this uses the AppKit control
struct FullWidthSegments: NSViewRepresentable {
    @Binding var selection: Float
    let options: [(value: Float, title: String)]

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> NSSegmentedControl {
        let control = NSSegmentedControl(labels: options.map { $0.title },
                                         trackingMode: .selectOne,
                                         target: context.coordinator,
                                         action: #selector(Coordinator.changed(_:)))
        control.segmentDistribution = .fillEqually
        control.controlSize = .small
        control.setContentHuggingPriority(.defaultLow, for: .horizontal)
        control.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return control
    }

    func updateNSView(_ control: NSSegmentedControl, context: Context) {
        context.coordinator.select = { selection = options[$0].value }
        control.selectedSegment = options.firstIndex { $0.value == selection } ?? -1
    }

    final class Coordinator: NSObject {
        var select: (Int) -> Void = { _ in }

        @objc
        func changed(_ sender: NSSegmentedControl) {
            select(sender.selectedSegment)
        }
    }
}
