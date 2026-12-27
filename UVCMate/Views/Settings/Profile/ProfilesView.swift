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

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            SectionTitle(title: "Available Profiles",
                         image: Image(systemName: "list.bullet"))
            // The selectable profiles form one group
            VStack(spacing: 0) {
                ProfileRow(profile: nil)
                ForEach(profileManager.profiles, id: \.self) { profile in
                    Divider()
                    ProfileRow(profile: profile)
                }
                Divider()
                NewProfileRow()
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

        }
        .frame(maxHeight: 300)
    }
}

/// Last entry of the list: a placeholder that turns into a name field
struct NewProfileRow: View {
    @State private var isNaming = false

    var body: some View {
        SectionView {
            if isNaming {
                NameEditor(initialName: "", isValid: { !$0.isEmpty }, onSave: save,
                           onCancel: { isNaming = false })
            } else {
                Button {
                    isNaming = true
                } label: {
                    Label("Save Current Profile…", systemImage: "plus.circle")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.vertical, 5)
            }
        }
    }

    private func save(_ name: String) {
        isNaming = false
        guard let device = DevicesManager.shared.selectedDevice,
              let controller = device.controller else {
            return
        }

        withAnimation {
            ProfileManager.shared.saveProfile(name, controller.getSettings())
            DevicesManager.shared.remember(name, for: device)
        }
    }
}

/// Inline text field, used to name a new profile and to rename one
struct NameEditor: View {
    let isValid: (String) -> Bool
    let onSave: (String) -> Void
    let onCancel: () -> Void

    @State private var name: String
    @FocusState private var isFocused: Bool

    init(initialName: String, isValid: @escaping (String) -> Bool,
         onSave: @escaping (String) -> Void, onCancel: @escaping () -> Void) {
        _name = State(initialValue: initialName)
        self.isValid = isValid
        self.onSave = onSave
        self.onCancel = onCancel
    }

    private var trimmed: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        HStack(spacing: Constants.Style.spacing) {
            TextField("Name", text: $name)
                .textFieldStyle(.roundedBorder)
                .focused($isFocused)
                .onSubmit(save)
            Button("Cancel", action: onCancel)
                .keyboardShortcut(.cancelAction)
            Button("Save", action: save)
                .disabled(!isValid(trimmed))
        }
        .controlSize(.small)
        .padding(.vertical, 3)
        .onAppear { isFocused = true }
    }

    private func save() {
        if isValid(trimmed) {
            onSave(trimmed)
        }
    }
}
