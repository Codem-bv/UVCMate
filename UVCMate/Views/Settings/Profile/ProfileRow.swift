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

    @State private var isRenaming = false

    var body: some View {
        SectionView {
            if isRenaming, let profile = profile {
                NameEditor(initialName: profile.name,
                           isValid: { $0 == profile.name || ProfileManager.shared.isAvailable($0) },
                           onSave: { rename(profile, to: $0) },
                           onCancel: { isRenaming = false })
            } else {
                buttons
            }
        }
    }

    private var buttons: some View {
        HStack(spacing: Constants.Style.spacing) {
            Text(profile?.name ?? "Camera Default")
                .lineLimit(1)
            Spacer()
            if let profile = profile {
                Menu {
                    Button("Update with Current Settings") {
                        update(profile)
                    }
                    Button("Rename…") {
                        isRenaming = true
                    }
                } label: {
                    Image(systemName: "pencil")
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .help("Edit this profile")
                .accessibilityLabel("Edit \(profile.name)")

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

    private func update(_ profile: Profile) {
        guard let device = DevicesManager.shared.selectedDevice,
              let controller = device.controller else {
            return
        }
        ProfileManager.shared.saveProfile(profile.name, controller.getSettings())
        DevicesManager.shared.remember(profile.name, for: device)
    }

    private func rename(_ profile: Profile, to name: String) {
        isRenaming = false
        guard ProfileManager.shared.isAvailable(name) else {
            return
        }
        let isStartup = UserSettings.shared.startupProfileName == profile.name
        ProfileManager.shared.renameProfile(profile, to: name)
        DevicesManager.shared.renameApplied(profile.name, to: name)
        if isStartup {
            UserSettings.shared.startupProfileName = name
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
