//
//  AppGroupHelper.swift
//  GithubStreakWidget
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
    
    // MARK: - Utility Methods
    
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

struct StreakData: Codable {
    let username: String
    let currentStreak: Int
    let longestStreak: Int
    let totalContributions: Int
    let lastContributionDate: String?
    let lastUpdated: String
}

struct ContributionData: Codable {
    let username: String
    let name: String?
    let avatarUrl: String?
    let totalContributions: Int
    let days: [ContributionDay]
}

struct ContributionDay: Codable {
    let date: String
    let count: Int
    let weekday: Int
}
