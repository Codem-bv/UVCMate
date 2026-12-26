//
//  Toggle.swift
//  UVCMate
//
//  Created by Itay Brenner on 8/7/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct Toggle: View {
    @Binding var isOn: Bool

    var body: some View {
        SwiftUI.Toggle("", isOn: $isOn.animation())
            .toggleStyle(.switch)
            .controlSize(.mini)
            .labelsHidden()
    }
}

struct AutoCheckbox: View {
    @Binding var isOn: Bool

    var body: some View {
        SwiftUI.Toggle("Auto", isOn: $isOn.animation())
            .toggleStyle(.checkbox)
    }
}
