//
//  Provider.swift
//  GithubStreakWidget
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    private let appGroupHelper = AppGroupHelper()
    
    func placeholder(in context: Context) -> StreakEntry {
        StreakEntry(
            date: Date(),
            currentStreak: 7,
            longestStreak: 120,
            username: "octocat",
            lastContributionDate: "2024-01-15",
            isStale: false
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> ()) {
        let entry = createEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> ()) {
        let currentEntry = createEntry()
        
        // Calculate next update time
        let nextUpdate = calculateNextUpdate()
        
        let timeline = Timeline(entries: [currentEntry], policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func createEntry() -> StreakEntry {
        if let widgetData = appGroupHelper.getWidgetData() {
            return StreakEntry(
                date: Date(),
                currentStreak: widgetData.currentStreak,
                longestStreak: widgetData.longestStreak,
                username: widgetData.username,
                lastContributionDate: widgetData.lastContributionDate,
                isStale: widgetData.isStale
            )
        } else {
            // Return placeholder data if no cached data is available
            return StreakEntry(
                date: Date(),
                currentStreak: 0,
                longestStreak: 0,
                username: "Unknown",
                lastContributionDate: nil,
                isStale: true
            )
        }
    }
    
    private func calculateNextUpdate() -> Date {
        let calendar = Calendar.current
        let now = Date()
        
        // Update at midnight + 10 minutes to reflect daily contributions
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        let midnight = calendar.startOfDay(for: tomorrow)
        let updateTime = calendar.date(byAdding: .minute, value: 10, to: midnight) ?? tomorrow
        
        // Also update every hour if data is stale
        let hourlyUpdate = calendar.date(byAdding: .hour, value: 1, to: now) ?? now
        
        // Return the earlier of the two times
        return min(updateTime, hourlyUpdate)
    }
}
