//
//  StatusBarManager.swift
//  UVCMate
//
//  Created by Itay Brenner on 25/1/22.
//  Copyright © 2022 Itaysoft. All rights reserved.
//

import Foundation
import Cocoa

class StatusBarManager {
    var statusBarItem: NSStatusItem!

    init() {
        statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusBarItem.button else {
            return
        }

        button.image = icon(open: false)
        button.imageScaling = NSImageScaling.scaleProportionallyDown
        button.target = self
        button.action = #selector(showCustomView)

        for name in [NSPopover.didShowNotification, NSPopover.didCloseNotification] {
            NotificationCenter.default.addObserver(self, selector: #selector(updateIcon),
                                                   name: name, object: nil)
        }
    }

    /// Outline while the popup is closed, filled while it is open
    private func icon(open: Bool) -> NSImage? {
        // The webcam symbol needs macOS 14
        let name: String
        if #available(macOS 14.0, *) {
            name = open ? "web.camera.fill" : "web.camera"
        } else {
            name = open ? "camera.fill" : "camera"
        }
        return NSImage(systemSymbolName: name, accessibilityDescription: "UVCMate")
    }

    @objc
    private func updateIcon() {
        // Asks the current popover, as a discarded one can report its closing late
        statusBarItem.button?.image = icon(open: WindowManager.shared.popover?.isShown == true)
    }

    @objc
    func showCustomView() {
        guard let button = statusBarItem?.button else {
            return
        }

        WindowManager.shared.toggleShowWindow(from: button)
    }
}
