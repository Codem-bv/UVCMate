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
        // Fix for SwiftUI Previews adding Statusbar Items constantly

        statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusBarItem.button else {
            return
        }

        button.image = NSImage(systemSymbolName: "camera.fill",
                               accessibilityDescription: "UVCMate")
        button.imageScaling = NSImageScaling.scaleProportionallyDown
        button.target = self
        button.action = #selector(showCustomView)
    }

    @objc
    func showCustomView() {
        guard let button = statusBarItem?.button else {
            return
        }

        WindowManager.shared.toggleShowWindow(from: button)
    }
}
