//
//  AppGroupHelper.swift
//  GithubStreak
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import Foundation

class AppGroupHelper {
    private let appGroupIdentifier = "group.com.githubstreak.app"
    private let cacheFileName = "streak_cache.json"
    
    private var containerURL: URL? {
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier)
    }
    
    private var cacheFileURL: URL? {
        return containerURL?.appendingPathComponent(cacheFileName)
    }
    
    // MARK: - Cache Management
    
    func saveCachedData(_ streakData: StreakData) {
        guard let cacheFileURL = cacheFileURL else {
            print("Failed to get cache file URL")
            return
        }
        
        let cachedData = CachedData(
            streakData: streakData,
            contributionData: nil,
            cachedAt: ISO8601DateFormatter().string(from: Date())
        )
        
        do {
            let data = try JSONEncoder().encode(cachedData)
            try data.write(to: cacheFileURL)
            print("Successfully cached streak data")
        } catch {
            print("Failed to cache data: \(error)")
        }
    }
    
    func saveCachedData(_ contributionData: ContributionData) {
        guard let cacheFileURL = cacheFileURL else {
            print("Failed to get cache file URL")
            return
        }
        
        // Load existing cache or create new
        var cachedData = loadCachedData()
        
        if cachedData == nil {
            // Create new cache with basic streak data
            let basicStreakData = StreakData(
                username: contributionData.username,
                currentStreak: 0,
                longestStreak: 0,
                totalContributions: contributionData.totalContributions,
                lastContributionDate: nil,
                lastUpdated: ISO8601DateFormatter().string(from: Date())
            )
            cachedData = CachedData(
                streakData: basicStreakData,
                contributionData: nil,
                cachedAt: ISO8601DateFormatter().string(from: Date())
            )
        }
        
        // Update with new contribution data
        let updatedCachedData = CachedData(
            streakData: cachedData!.streakData,
            contributionData: contributionData,
            cachedAt: ISO8601DateFormatter().string(from: Date())
        )
        
        do {
            let data = try JSONEncoder().encode(updatedCachedData)
            try data.write(to: cacheFileURL)
            print("Successfully cached contribution data")
        } catch {
            print("Failed to cache contribution data: \(error)")
        }
    }
    
    func loadCachedData() -> CachedData? {
        guard let cacheFileURL = cacheFileURL else {
            print("Failed to get cache file URL")
            return nil
        }
        
        guard FileManager.default.fileExists(atPath: cacheFileURL.path) else {
            print("Cache file does not exist")
            return nil
        }
        
        do {
            let data = try Data(contentsOf: cacheFileURL)
            let cachedData = try JSONDecoder().decode(CachedData.self, from: data)
            
            // Check if cache is expired
            if cachedData.isExpired {
                print("Cache is expired")
                return nil
            }
            
            return cachedData
        } catch {
            print("Failed to load cached data: \(error)")
            return nil
        }
    }
    
    func clearCache() {
        guard let cacheFileURL = cacheFileURL else {
            print("Failed to get cache file URL")
            return
        }
        
        do {
            if FileManager.default.fileExists(atPath: cacheFileURL.path) {
                try FileManager.default.removeItem(at: cacheFileURL)
                print("Successfully cleared cache")
            }
        } catch {
            print("Failed to clear cache: \(error)")
        }
    }
    
    // MARK: - Widget Data
    
    func getWidgetData() -> WidgetStreakData? {
        guard let cachedData = loadCachedData() else {
            return nil
        }
        
        return WidgetStreakData(
            currentStreak: cachedData.streakData.currentStreak,
            longestStreak: cachedData.streakData.longestStreak,
            lastContributionDate: cachedData.streakData.lastContributionDate,
            lastUpdated: cachedData.streakData.lastUpdated,
            username: cachedData.streakData.username
        )
    }
    
    // MARK: - Settings
    
    func saveSettings(_ settings: AppSettings) {
        guard let containerURL = containerURL else {
            print("Failed to get container URL")
            return
        }
        
        let settingsFileURL = containerURL.appendingPathComponent("settings.json")
        
        do {
            let data = try JSONEncoder().encode(settings)
            try data.write(to: settingsFileURL)
            print("Successfully saved settings")
        } catch {
            print("Failed to save settings: \(error)")
        }
    }
    
    func loadSettings() -> AppSettings? {
        guard let containerURL = containerURL else {
            print("Failed to get container URL")
            return nil
        }
        
        let settingsFileURL = containerURL.appendingPathComponent("settings.json")
        
        guard FileManager.default.fileExists(atPath: settingsFileURL.path) else {
            return AppSettings.default
        }
        
        do {
            let data = try Data(contentsOf: settingsFileURL)
            return try JSONDecoder().decode(AppSettings.self, from: data)
        } catch {
            print("Failed to load settings: \(error)")
            return AppSettings.default
        }
    }
    
    // MARK: - Utility Methods
    
    func getCacheSize() -> Int64 {
        guard let cacheFileURL = cacheFileURL else {
            return 0
        }
        
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: cacheFileURL.path)
            return attributes[.size] as? Int64 ?? 0
        } catch {
            return 0
        }
    }
    
    func getCacheAge() -> TimeInterval? {
        guard let cachedData = loadCachedData() else {
            return nil
        }
        
        return cachedData.cachedDate?.timeIntervalSinceNow
    }
    
    func isCacheValid() -> Bool {
        guard let cachedData = loadCachedData() else {
            return false
        }
        
        return !cachedData.isExpired
    }
}

// MARK: - Supporting Models

struct CachedData: Codable {
    let streakData: StreakData
    let contributionData: ContributionData?
    let cachedAt: String
    
    var cachedDate: Date? {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: cachedAt)
    }
    
    var isExpired: Bool {
        guard let cachedDate = cachedDate else { return true }
        return Date().timeIntervalSince(cachedDate) > 3600 // 1 hour
    }
}

struct WidgetStreakData: Codable {
    let currentStreak: Int
    let longestStreak: Int
    let lastContributionDate: String?
    let lastUpdated: String
    let username: String
    
    var lastUpdatedDate: Date? {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: lastUpdated)
    }
    
    var isStale: Bool {
        guard let lastUpdatedDate = lastUpdatedDate else { return true }
        return Date().timeIntervalSince(lastUpdatedDate) > 7200 // 2 hours for widget
    }
}

struct AppSettings: Codable {
    let githubUsername: String?
    let serverURL: String
    let refreshInterval: Int
    let useLocalTime: Bool
    let showHeatmap: Bool
    
    static let `default` = AppSettings(
        githubUsername: nil,
        serverURL: "http://localhost:3000",
        refreshInterval: 60,
        useLocalTime: false,
        showHeatmap: true
    )
}
