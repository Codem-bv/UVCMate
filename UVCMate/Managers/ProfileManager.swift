//
//  ProfileManager.swift
//  UVCMate
//
//  Created by Itay Brenner on 8/7/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import Combine

final class ProfileManager: ObservableObject {
    static let shared = ProfileManager()

    @Published private(set) var profiles: [Profile] = []

    private init() {
        if let savedProfiles = UserDefaults.standard.object(forKey: "profiles") as? Data {
            let decoder = JSONDecoder()
            if let profiles = try? decoder.decode([Profile].self, from: savedProfiles) {
                self.profiles = profiles
            }
        }
    }

    /// Saving under an existing name replaces that profile
    func saveProfile(_ name: String, _ settings: DeviceSettings) {
        let profile = Profile(name: name, settings: settings)
        if let index = profiles.firstIndex(of: profile) {
            profiles[index] = profile
        } else {
            profiles.append(profile)
        }
        saveProfiles()
    }

    /// A name is free when it is not empty and no other profile uses it
    func isAvailable(_ name: String) -> Bool {
        return !name.isEmpty && !profiles.contains { $0.name == name }
    }

    func renameProfile(_ profile: Profile, to name: String) {
        guard let index = profiles.firstIndex(of: profile), isAvailable(name) else {
            return
        }

        profiles[index] = Profile(name: name, settings: profile.settings)
        saveProfiles()
    }

    func deleteProfile(_ profile: Profile) {
        guard let index = profiles.firstIndex(of: profile) else {
            return
        }

        profiles.remove(at: index)
        saveProfiles()
    }

    private func saveProfiles() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(profiles) {
            UserDefaults.standard.set(encoded, forKey: "profiles")
        }
    }
}
