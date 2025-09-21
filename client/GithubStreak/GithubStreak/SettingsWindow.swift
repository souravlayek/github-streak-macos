//
//  SettingsWindow.swift
//  GithubStreak
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import SwiftUI

struct SettingsWindow: View {
    @State private var githubToken: String = ""
    @State private var githubUsername: String = ""
    @State private var serverURL: String = "http://localhost:3000"
    @State private var refreshInterval: Int = 60
    @State private var useLocalTime: Bool = false
    @State private var showHeatmap: Bool = true
    @State private var isLoading: Bool = false
    @State private var errorMessage: String = ""
    @State private var successMessage: String = ""
    
    private let authService = AuthService()
    private let networkService = NetworkService()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("GitHub Streak Settings")
                .font(.title2)
                .fontWeight(.bold)
            
            Form {
                Section("Authentication") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("GitHub Personal Access Token")
                            .font(.headline)
                        SecureField("Enter your GitHub token", text: $githubToken)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        Text("Create a token at github.com/settings/tokens with 'read:user' scope")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("GitHub Username (optional)")
                            .font(.headline)
                        TextField("Your GitHub username", text: $githubUsername)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        Text("Leave empty to use the authenticated user")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Server Configuration") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Server URL")
                            .font(.headline)
                        TextField("Server URL", text: $serverURL)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        Text("URL of the GitHub Streak server")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Display Options") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Refresh Interval (minutes)")
                            .font(.headline)
                        Stepper(value: $refreshInterval, in: 5...1440, step: 5) {
                            Text("\(refreshInterval) minutes")
                        }
                    }
                    
                    Toggle("Use Local Time", isOn: $useLocalTime)
                    Toggle("Show Heatmap in Widget", isOn: $showHeatmap)
                }
            }
            .formStyle(GroupedFormStyle())
            
            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            if !successMessage.isEmpty {
                Text(successMessage)
                    .foregroundColor(.green)
                    .font(.caption)
            }
            
            HStack(spacing: 12) {
                Button("Test Connection") {
                    testConnection()
                }
                .disabled(isLoading || githubToken.isEmpty)
                
                Button("Save Settings") {
                    saveSettings()
                }
                .disabled(isLoading)
                .buttonStyle(.borderedProminent)
                
                Button("Cancel") {
                    NSApplication.shared.keyWindow?.close()
                }
            }
        }
        .padding()
        .frame(width: 400, height: 500)
        .onAppear {
            loadSettings()
        }
    }
    
    private func loadSettings() {
        githubToken = authService.getStoredToken() ?? ""
        githubUsername = UserDefaults.standard.string(forKey: "github_username") ?? ""
        serverURL = UserDefaults.standard.string(forKey: "server_url") ?? "http://localhost:3000"
        refreshInterval = UserDefaults.standard.integer(forKey: "refresh_interval")
        if refreshInterval == 0 { refreshInterval = 60 }
        useLocalTime = UserDefaults.standard.bool(forKey: "use_local_time")
        showHeatmap = UserDefaults.standard.bool(forKey: "show_heatmap")
    }
    
    private func saveSettings() {
        isLoading = true
        errorMessage = ""
        successMessage = ""
        
        // Save token
        if !githubToken.isEmpty {
            authService.storeToken(githubToken)
        }
        
        // Save other settings
        UserDefaults.standard.set(githubUsername, forKey: "github_username")
        UserDefaults.standard.set(serverURL, forKey: "server_url")
        UserDefaults.standard.set(refreshInterval, forKey: "refresh_interval")
        UserDefaults.standard.set(useLocalTime, forKey: "use_local_time")
        UserDefaults.standard.set(showHeatmap, forKey: "show_heatmap")
        
        successMessage = "Settings saved successfully!"
        isLoading = false
        
        // Close window after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            NSApplication.shared.keyWindow?.close()
        }
    }
    
    private func testConnection() {
        isLoading = true
        errorMessage = ""
        successMessage = ""
        
        Task {
            do {
                let isValid = try await networkService.validateToken(githubToken)
                DispatchQueue.main.async {
                    if isValid {
                        self.successMessage = "Connection successful!"
                    } else {
                        self.errorMessage = "Invalid token or connection failed"
                    }
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Connection failed: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}
