//
//  GithubStreakApp.swift
//  GithubStreak
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import SwiftUI

@main
struct GithubStreakApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
