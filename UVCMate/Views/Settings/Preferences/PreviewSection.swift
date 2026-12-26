//
//  PreviewSection.swift
//  UVCMate
//
//  Created by Itay Brenner on 9/7/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct PreviewSection: View {
    @ObservedObject var settings = UserSettings.shared

    @ObservedObject var manager = DevicesManager.shared

    /// Only what the selected camera supports
    private var qualities: [PreviewQuality] {
        PreviewQuality.allCases.filter { quality in
            guard quality != .automatic, quality != settings.previewQuality else { return true }
            guard let device = manager.selectedDevice?.avDevice else { return false }
            return quality.format(for: device) != nil
        }
    }

    var body: some View {
        SectionView {
            SectionTitle(title: "Preview",
                         image: Image(systemName: "photo"))

            SettingRow(title: "Preview size") {
                PopUp(selection: $settings.cameraPreviewSize,
                      options: [(.disabled, "Disabled"), (.small, "Small"), (.medium, "Medium"),
                                (.large, "Large"), (.extraLarge, "Extra Large")])
                    .frame(width: PopUp<PreviewSizeSettings>.width)
            }

            SettingRow(title: "Video quality") {
                PopUp(selection: $settings.previewQuality,
                      options: qualities.map { ($0, $0.title) })
                    .frame(width: PopUp<PreviewQuality>.width)
            }
            SettingRow(title: "Mirror preview") {
                Toggle(isOn: $settings.mirrorPreview)
            }
        }
    }
}
