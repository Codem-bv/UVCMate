//
//  UnsupportedView.swift
//  UVCMate
//
//  Created by Itay Brenner on 26/6/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct UnsupportedView: View {
    var body: some View {
        VStack(spacing: Constants.Style.spacing) {
            Image(systemName: "video.slash")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text("Unsupported Camera")
                .font(.headline)
            Text("Connect a UVC compliant camera.")
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Constants.Style.margin)
    }
}
