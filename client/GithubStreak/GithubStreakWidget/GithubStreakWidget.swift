//
//  GithubStreakWidget.swift
//  GithubStreakWidget
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import WidgetKit
import SwiftUI

struct GithubStreakWidget: Widget {
    let kind: String = "GithubStreakWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            StreakWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("GitHub Streak")
        .description("Track your GitHub contribution streak")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
