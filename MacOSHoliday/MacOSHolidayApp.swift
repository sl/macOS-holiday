//
//  MacOSHolidayApp.swift
//  MacOSHoliday
//
//  Created by Sam Lazarus on 12/15/26.
//

import SwiftUI

@main
struct MacOSHolidayApp: App {
    init() {
        let ownProcess = ProcessInfo.processInfo.processIdentifier
        let windowGeometry = WindowGeometry(pollingFrequency: 120, excludedPIDs: [ownProcess])
        
        let window = NSWindow()
        let view = ContentView(windowGeometry: windowGeometry)
        let hostingController = NSHostingController(rootView: view)
        window.contentView = hostingController.view
        window.styleMask = [.borderless]
        window.ignoresMouseEvents = true
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .floating
        window.setFrame(NSScreen.main!.frame, display: true)
        window.makeKeyAndOrderFront(nil)
    }

    var body: some Scene {
        MenuBarExtra("macOS Holiday", systemImage: "gift", isInserted: .constant(true)) {
            Text("Ooga Booga Dance Party")
        }
    }
}
