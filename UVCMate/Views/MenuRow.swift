//
//  TabSelectorView.swift
//  UVCMate
//
//  Created by Itay Brenner on 16/6/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct MenuRow: View {
    let title: String
    let icon: String
    let section: Int
    @Binding var selection: Int?
    @State private var hovering = false

    var body: some View {
        Button {
            withAnimation(.easeOut(duration: 0.15)) {
                selection = selection == section ? nil : section
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .frame(width: 18)
                Text(title)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .medium))
                    .rotationEffect(.degrees(selection == section ? 90 : 0))
            }
            .frame(height: 24)
            .padding(.horizontal, 4)
            .background(RoundedRectangle(cornerRadius: 6).fill(Color.primary.opacity(hovering ? 0.08 : 0)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .padding(.horizontal, -4)
    }
}
