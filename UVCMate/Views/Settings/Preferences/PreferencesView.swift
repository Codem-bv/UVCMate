//
//  PreferencesView.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/25/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import SwiftUI

struct PreferencesView: View {
    var body: some View {
        VStack(spacing: Constants.Style.spacing) {
            ApplicationSection()
            PreviewSection()
            ReadWriteSection()
        }
    }
}
