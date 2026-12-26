//
//  AppDelegate.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/19/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Cocoa
import SwiftUI

@main
final class AppDelegate: NSObject, NSApplicationDelegate {

    var statusBarManager: StatusBarManager = StatusBarManager()

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // With no window open, macOS must not quit the app, or it would miss wake events
        ProcessInfo.processInfo.disableAutomaticTermination("Keeping camera settings applied")
        ProcessInfo.processInfo.disableSuddenTermination()
        DevicesManager.shared.startMonitoring()
        DevicesManager.shared.applyStartupProfile()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}
