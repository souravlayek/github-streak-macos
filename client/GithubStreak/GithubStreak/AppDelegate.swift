//
//  AppDelegate.swift
//  GithubStreak
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    var menubarController: MenubarController?
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Hide the app from the dock
        NSApp.setActivationPolicy(.accessory)
        
        // Initialize the menubar controller
        menubarController = MenubarController()
        
        // Start the menubar item
        menubarController?.setupMenubar()
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        // Clean up resources
        menubarController?.cleanup()
    }
    
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
}
