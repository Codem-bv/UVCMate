//
//  ApplicationSection.swift
//  UVCMate
//
//  Created by Itay Brenner on 9/7/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct ApplicationSection: View {
    @ObservedObject var settings = UserSettings.shared

    var body: some View {
        SectionView {
            SectionTitle(title: "Application",
                         image: Image(systemName: "flag"))

            SettingRow(title: "Open at login") {
                Toggle(isOn: $settings.openAtLogin)
            }
        }
    }
}
