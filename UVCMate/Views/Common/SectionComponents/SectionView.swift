//
//  SectionView.swift
//  UVCMate
//
//  Created by Itay Brenner on 18/6/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

struct SectionView<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            content()
        }
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension View {
    /// Rounded corners with a hairline drawn inside the bounds, so it is never cut off
    func outlined() -> some View {
        let shape = RoundedRectangle(cornerRadius: Constants.Style.cornerRadius, style: .continuous)
        return clipShape(shape)
            .overlay(shape.strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1))
    }
}

/// A label on the left and its control on the right
struct SettingRow<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            content().labelsHidden()
        }
    }
}

/// A dropdown with a fixed width. SwiftUI pickers size themselves to their text.
struct PopUp<Value: Hashable>: NSViewRepresentable {
    static var width: CGFloat { 140 }

    @Binding var selection: Value
    let options: [(value: Value, title: String)]

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> NSPopUpButton {
        let button = NSPopUpButton(frame: .zero, pullsDown: false)
        button.controlSize = .small
        button.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        button.target = context.coordinator
        button.action = #selector(Coordinator.changed(_:))
        button.setContentHuggingPriority(.defaultLow, for: .horizontal)
        button.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return button
    }

    func updateNSView(_ button: NSPopUpButton, context: Context) {
        context.coordinator.select = { selection = options[$0].value }
        button.removeAllItems()
        // Added as menu items, because addItem(withTitle:) merges equal titles
        for option in options {
            button.menu?.addItem(NSMenuItem(title: option.title, action: nil, keyEquivalent: ""))
        }
        button.selectItem(at: options.firstIndex { $0.value == selection } ?? 0)
    }

    final class Coordinator: NSObject {
        var select: (Int) -> Void = { _ in }

        @objc
        func changed(_ sender: NSPopUpButton) {
            select(sender.indexOfSelectedItem)
        }
    }
}
