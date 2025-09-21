//
//  StreakWidgetView.swift
//  GithubStreakWidget
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import WidgetKit
import SwiftUI

struct StreakWidgetView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    let entry: StreakEntry
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(entry.streakStatus.emoji)
                    .font(.title2)
                Spacer()
                if entry.isStale {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                }
            }
            
            VStack(spacing: 4) {
                Text("\(entry.currentStreak)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(entry.streakStatus.color)
                
                Text(entry.displayText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(entry.username)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .padding()
    }
}

struct MediumWidgetView: View {
    let entry: StreakEntry
    
    var body: some View {
        HStack(spacing: 16) {
            // Left side - Streak info
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(entry.streakStatus.emoji)
                        .font(.title2)
                    Text("GitHub Streak")
                        .font(.headline)
                        .fontWeight(.semibold)
                    Spacer()
                    if entry.isStale {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                            .font(.caption)
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Current:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(entry.currentStreak)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(entry.streakStatus.color)
                    }
                    
                    HStack {
                        Text("Longest:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(entry.longestStreak)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    if let lastContribution = entry.lastContributionDate {
                        HStack {
                            Text("Last:")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(formatDate(lastContribution))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                Text(entry.username)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            // Right side - Visual representation
            VStack(spacing: 8) {
                Text("7 Days")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Simple 7-day representation
                HStack(spacing: 2) {
                    ForEach(0..<7, id: \.self) { day in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(day < 3 ? entry.streakStatus.color : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 20)
                    }
                }
                
                Spacer()
                
                if entry.isStale {
                    Text("Data may be outdated")
                        .font(.caption2)
                        .foregroundColor(.orange)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .padding()
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = formatter.date(from: dateString) else {
            return dateString
        }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateStyle = .short
        return displayFormatter.string(from: date)
    }
}

#Preview(as: .systemSmall) {
    GithubStreakWidget()
} timeline: {
    StreakEntry(
        date: Date(),
        currentStreak: 7,
        longestStreak: 120,
        username: "octocat",
        lastContributionDate: "2024-01-15",
        isStale: false
    )
    StreakEntry(
        date: Date(),
        currentStreak: 0,
        longestStreak: 120,
        username: "octocat",
        lastContributionDate: "2024-01-10",
        isStale: true
    )
}

#Preview(as: .systemMedium) {
    GithubStreakWidget()
} timeline: {
    StreakEntry(
        date: Date(),
        currentStreak: 15,
        longestStreak: 120,
        username: "octocat",
        lastContributionDate: "2024-01-15",
        isStale: false
    )
    StreakEntry(
        date: Date(),
        currentStreak: 0,
        longestStreak: 120,
        username: "octocat",
        lastContributionDate: "2024-01-10",
        isStale: true
    )
}
