//
//  AuthService.swift
//  GithubStreak
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import Foundation
import Security

class AuthService {
    private let keychain = KeychainHelper()
    
    // MARK: - Token Management
    
    func storeToken(_ token: String) {
        keychain.store(key: "github_token", value: token)
    }
    
    func getStoredToken() -> String? {
        return keychain.retrieve(key: "github_token")
    }
    
    func removeToken() {
        keychain.delete(key: "github_token")
    }
    
    func hasValidToken() -> Bool {
        return getStoredToken() != nil
    }
    
    // MARK: - Token Validation
    
    func validateStoredToken() async -> Bool {
        guard let token = getStoredToken() else {
            return false
        }
        
        let networkService = NetworkService()
        
        do {
            return try await networkService.validateToken(token)
        } catch {
            print("Token validation failed: \(error)")
            return false
        }
    }
    
    // MARK: - User Session
    
    func isLoggedIn() -> Bool {
        return hasValidToken()
    }
    
    func logout() {
        removeToken()
        // Clear any cached user data
        UserDefaults.standard.removeObject(forKey: "github_username")
        UserDefaults.standard.removeObject(forKey: "cached_streak_data")
    }
    
    // MARK: - Settings Management
    
    func getUsername() -> String? {
        return UserDefaults.standard.string(forKey: "github_username")
    }
    
    func setUsername(_ username: String) {
        UserDefaults.standard.set(username, forKey: "github_username")
    }
    
    func getServerURL() -> String {
        return UserDefaults.standard.string(forKey: "server_url") ?? "http://localhost:3000"
    }
    
    func setServerURL(_ url: String) {
        UserDefaults.standard.set(url, forKey: "server_url")
    }
}
