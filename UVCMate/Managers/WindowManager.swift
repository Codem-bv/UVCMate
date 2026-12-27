//
//  WindowManager.swift
//  UVCMate
//
//  Created by Itay Brenner on 25/1/22.
//  Copyright © 2022 Itaysoft. All rights reserved.
//

import Foundation
import AppKit
import SwiftUI

class WindowManager: NSObject {
    static let shared = WindowManager()

    private(set) var popover: NSPopover?
    private var isShowing: Bool = false

    func toggleShowWindow(from button: NSButton) {
        if isShowing {
            closeWindow()
        } else {
            showWindow(from: button)
        }
    }

    func showWindow(from button: NSButton) {
        // Discard the previous popover so it cannot stop or restart the new preview
        popover?.delegate = nil
        popover?.close()
        popover?.contentViewController = nil


        let contentView = ContentView()

        let hostingController = NSHostingController(rootView: contentView)
        // Keeps the popover size in step with the content, e.g. when a tab opens
        hostingController.sizingOptions = .preferredContentSize

        popover = NSPopover()
        popover?.contentViewController = hostingController
        popover?.contentSize = hostingController.view.fittingSize
        popover?.behavior = .transient
        popover?.delegate = self
        DispatchQueue.main.async { [weak self] in
            // The button uses flipped coordinates: maxY is its bottom edge
            self?.popover?.show(relativeTo: button.bounds, of: button, preferredEdge: .maxY)
            self?.popover?.contentViewController?.view.window?.makeKey()
        }

        isShowing = true
    }

    func closeWindow() {
        isShowing = false

        popover?.performClose(nil)
    }
}

extension WindowManager: NSPopoverDelegate {
    func popoverShouldDetach(_ popover: NSPopover) -> Bool {
        return true
    }

    func popoverDidClose(_ notification: Notification) {
        // Releasing the content also releases the preview and its capture session
        guard notification.object as? NSPopover === popover else { return }
        popover?.contentViewController = nil
    }

    func popoverWillClose(_ notification: Notification) {
        guard notification.object as? NSPopover === popover else { return }
        NotificationCenter.default.post(name: .windowClose, object: nil)
        isShowing = false
    }

    func popoverDidDetach(_ popover: NSPopover) {
        // Disable dragging, only dragging with the preview is allowed
        popover.contentViewController?.view.window?.isMovableByWindowBackground = false
    }
}
