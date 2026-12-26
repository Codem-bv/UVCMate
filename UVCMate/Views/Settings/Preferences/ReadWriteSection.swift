//
//  ReadWriteSection.swift
//  UVCMate
//
//  Created by Itay Brenner on 9/7/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct ReadWriteSection: View {
    @ObservedObject var settings = UserSettings.shared

    private let rates: [(value: RefreshSettingsRate, title: String)] = [
        (.disabled, "Disabled"), (.halfSecond, "Every 0.5 Seconds"),
        (.oneSecond, "Every 1 Second"), (.twoSeconds, "Every 2 Seconds")
    ]

    var body: some View {
        SectionView {
            SectionTitle(title: "Camera sync",
                         image: Image(systemName: "arrow.left.arrow.right"))

            SettingRow(title: "Read settings") {
                PopUp(selection: $settings.readRate, options: rates)
                    .frame(width: PopUp<RefreshSettingsRate>.width)
            }
            .help("UVCMate will read the configuration from the camera every X amount of time.")
            SettingRow(title: "Write settings") {
                PopUp(selection: $settings.writeRate, options: rates)
                    .frame(width: PopUp<RefreshSettingsRate>.width)
            }
            .help("UVCMate will write the configuration to the camera every X amount of time.")
        }
    }
}
