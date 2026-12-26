//
//  ProfilesView.swift
//  UVCMate
//
//  Created by Itay Brenner on 26/6/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct ProfilesView: View {
    @ObservedObject var profileManager = ProfileManager.shared

    @ObservedObject var settings = UserSettings.shared

    @State private var isAddingProfile = false
    @State private var profileName = ""

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            // The selectable profiles form one group
            VStack(spacing: 0) {
                ProfileRow(profile: nil)
                ForEach(profileManager.profiles, id: \.self) { profile in
                    Divider()
                    ProfileRow(profile: profile)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 2)
            .background(Color.primary.opacity(0.04))
            .outlined()

            if !profileManager.profiles.isEmpty {
                SettingRow(title: "Apply at startup") {
                    PopUp(selection: $settings.startupProfileName,
                          options: [(nil, "None")] + profileManager.profiles.map { (Optional($0.name), $0.name) })
                        .frame(width: PopUp<String?>.width)
                }
                .padding(.top, Constants.Style.spacing)

                SettingRow(title: "Keep profile applied") {
                    Toggle(isOn: $settings.keepProfileApplied)
                }
                .help("Reapply the last applied profile after sleep, replugging or a camera reset")
            }

            Button("Save Current Profile…") {
                isAddingProfile.toggle()
            }
            .padding(.top, Constants.Style.spacing)
            .alert("Save Profile", isPresented: $isAddingProfile) {
                TextField("Name", text: $profileName)
                Button("Save", action: {
                    addNewProfile()
                    isAddingProfile = false
                })
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Please enter the name for your profile")
            }
        }
        .frame(maxHeight: 300)
    }

    private func addNewProfile() {
        guard let device = DevicesManager.shared.selectedDevice,
            let controller = device.controller else {
            return
        }

        guard !profileName.trimmingCharacters(in: .whitespaces).isEmpty else {
            return
        }

        withAnimation {
            profileManager.saveProfile(profileName, controller.getSettings())
            DevicesManager.shared.remember(profileName, for: device)
            profileName = ""
        }
    }
}
