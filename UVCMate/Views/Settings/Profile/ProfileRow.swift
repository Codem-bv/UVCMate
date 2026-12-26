//
//  ProfileRow.swift
//  UVCMate
//
//  Created by Itay Brenner on 12/8/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct ProfileRow: View {
    /// nil is the camera's factory default
    let profile: Profile?

    var body: some View {
        SectionView {
            HStack(spacing: Constants.Style.spacing) {
                Text(profile?.name ?? "Camera Default")
                Spacer()
                if profile != nil {
                    Button {
                        deleteProfile()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .help("Delete this profile")
                }
                Button("Apply") {
                    applyProfile()
                }
            }
            .controlSize(.small)
            .padding(.vertical, 3)
        }
    }

    private func applyProfile() {
        guard let device = DevicesManager.shared.selectedDevice else {
            return
        }

        if let profile = profile {
            DevicesManager.shared.apply(profile.settings, named: profile.name, to: device)
        } else {
            device.controller?.resetDefault()
            DevicesManager.shared.remember(nil, for: device)
        }
    }

    private func deleteProfile() {
        guard let profile = profile else {
            return
        }
        if UserSettings.shared.startupProfileName == profile.name {
            UserSettings.shared.startupProfileName = nil
        }
        withAnimation {
            ProfileManager.shared.deleteProfile(profile)
        }
    }
}
