//
//  StreakEntry.swift
//  GithubStreakWidget
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import WidgetKit
import SwiftUI

struct StreakEntry: TimelineEntry {
    let date: Date
    let currentStreak: Int
    let longestStreak: Int
    let username: String
    let lastContributionDate: String?
    let isStale: Bool
    
    var lastContributionDateObject: Date? {
        guard let lastContributionDate = lastContributionDate else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: lastContributionDate)
    }
    
    var streakStatus: StreakStatus {
        if currentStreak == 0 {
            return .broken
        } else if currentStreak < 7 {
            return .new
        } else if currentStreak < 30 {
            return .building
        } else if currentStreak < 100 {
            return .strong
        } else {
            return .legendary
        }
    }
    
    var displayText: String {
        if currentStreak == 0 {
            return "No streak"
        } else if currentStreak == 1 {
            return "1 day"
        } else {
            return "\(currentStreak) days"
        }
    }
    
    var lastUpdatedText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

enum StreakStatus {
    case broken
    case new
    case building
    case strong
    case legendary
    
    var emoji: String {
        switch self {
        case .broken:
            return "💔"
        case .new:
            return "🔥"
        case .building:
            return "🔥🔥"
        case .strong:
            return "🔥🔥🔥"
        case .legendary:
            return "🔥🔥🔥🔥"
        }
    }
    
    var color: Color {
        switch self {
        case .broken:
            return .gray
        case .new:
            return .orange
        case .building:
            return .red
        case .strong:
            return .purple
        case .legendary:
            return .yellow
        }
    }
    
    var description: String {
        switch self {
        case .broken:
            return "Streak broken"
        case .new:
            return "New streak"
        case .building:
            return "Building momentum"
        case .strong:
            return "Strong streak"
        case .legendary:
            return "Legendary streak"
        }
    }
}
