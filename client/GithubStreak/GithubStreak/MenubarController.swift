//
//  MenubarController.swift
//  GithubStreak
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import Cocoa
import SwiftUI

class MenubarController: ObservableObject {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var settingsWindow: NSWindow?
    
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let networkService = NetworkService()
    private let authService = AuthService()
    private let appGroupHelper = AppGroupHelper()
    
    init() {
        setupStatusItem()
        loadCachedData()
    }
    
    func setupMenubar() {
        // Status item is already set up in init
        refreshData()
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        guard let statusItem = statusItem else { return }
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "flame.fill", accessibilityDescription: "GitHub Streak")
            button.action = #selector(statusItemClicked)
            button.target = self
        }
        
        setupMenu()
    }
    
    private func setupMenu() {
        guard let statusItem = statusItem else { return }
        
        let menu = NSMenu()
        
        // Current streak item
        let streakItem = NSMenuItem(title: "Current Streak: \(currentStreak)", action: nil, keyEquivalent: "")
        streakItem.isEnabled = false
        menu.addItem(streakItem)
        
        // Longest streak item
        let longestItem = NSMenuItem(title: "Longest Streak: \(longestStreak)", action: nil, keyEquivalent: "")
        longestItem.isEnabled = false
        menu.addItem(longestItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Refresh item
        let refreshItem = NSMenuItem(title: "Refresh", action: #selector(refreshData), keyEquivalent: "r")
        refreshItem.target = self
        menu.addItem(refreshItem)
        
        // Settings item
        let settingsItem = NSMenuItem(title: "Settings", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Quit item
        let quitItem = NSMenuItem(title: "Quit GitHub Streak", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusItem.menu = menu
    }
    
    @objc private func statusItemClicked() {
        // This is handled by the menu, but we can add additional functionality here if needed
    }
    
    @objc private func refreshData() {
        Task {
            await performRefresh()
        }
    }
    
    @objc private func openSettings() {
        if settingsWindow == nil {
            let settingsView = SettingsWindow()
            let hostingController = NSHostingController(rootView: settingsView)
            
            settingsWindow = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 400, height: 300),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            
            settingsWindow?.title = "GitHub Streak Settings"
            settingsWindow?.contentViewController = hostingController
            settingsWindow?.center()
            settingsWindow?.makeKeyAndOrderFront(nil)
        } else {
            settingsWindow?.makeKeyAndOrderFront(nil)
        }
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    private func loadCachedData() {
        if let cachedData = appGroupHelper.loadCachedData() {
            DispatchQueue.main.async {
                self.currentStreak = cachedData.streakData.currentStreak
                self.longestStreak = cachedData.streakData.longestStreak
                self.updateMenu()
            }
        }
    }
    
    private func performRefresh() async {
        DispatchQueue.main.async {
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            // Check if we have a valid token
            guard let token = authService.getStoredToken() else {
                DispatchQueue.main.async {
                    self.errorMessage = "No GitHub token found. Please configure in Settings."
                    self.isLoading = false
                }
                return
            }
            
            // Get username from settings or use authenticated user
            let username = UserDefaults.standard.string(forKey: "github_username") ?? ""
            
            if username.isEmpty {
                // Get profile to determine username
                let profile = try await networkService.getProfile(token: token)
                UserDefaults.standard.set(profile.login, forKey: "github_username")
            }
            
            let finalUsername = UserDefaults.standard.string(forKey: "github_username") ?? ""
            
            // Fetch streak data
            let streakData = try await networkService.getStreakData(username: finalUsername, token: token)
            
            DispatchQueue.main.async {
                self.currentStreak = streakData.currentStreak
                self.longestStreak = streakData.longestStreak
                self.isLoading = false
                self.errorMessage = nil
                
                // Update menu and cache
                self.updateMenu()
                self.appGroupHelper.saveCachedData(streakData)
            }
            
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to fetch data: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    private func updateMenu() {
        setupMenu() // Rebuild menu with updated data
    }
    
    func cleanup() {
        statusItem = nil
        popover = nil
        settingsWindow = nil
    }
}
