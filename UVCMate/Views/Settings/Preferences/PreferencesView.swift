//
//  PreferencesView.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/25/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import SwiftUI

struct PreferencesView: View {
    private func info(_ key: String) -> String {
        return Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
    }

    var body: some View {
        VStack(spacing: Constants.Style.spacing) {
            ApplicationSection()
            PreviewSection()

            Divider()
            VStack(spacing: 2) {
                Text("UVCMate \(info("CFBundleShortVersionString"))")
                Text("© 2026 Codem")
            }
            .font(.system(size: 11))
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity)
        }
    }
}
