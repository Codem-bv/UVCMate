//
//  SectionTitle.swift
//  UVCMate
//
//  Created by Itay Brenner on 4/7/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct SectionTitle<Content: View>: View {
    let title: String
    let image: Image
    let accessoryContent: () -> Content

    init(title: String, image: Image, @ViewBuilder accessoryContent: @escaping () -> Content = { EmptyView() }) {
        self.title = title
        self.image = image
        self.accessoryContent = accessoryContent
    }

    var body: some View {
        HStack(spacing: Constants.Style.spacing) {
            image
                .foregroundColor(.secondary)
                .frame(width: 16)
            Text(title)
                .font(.system(size: 13, weight: .medium))
            Spacer()
            accessoryContent()
        }
        .frame(minHeight: 18)
    }
}
