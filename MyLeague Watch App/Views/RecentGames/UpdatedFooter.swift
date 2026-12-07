//
//  UpdatedFooter.swift
//  MyLeague
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// "Updated 5 min. ago" under the games, plus why the last refresh failed.
/// With Wi-Fi off you still see your games, and this tells you how old they are.
struct UpdatedFooter: View {
    let fetchedAt: Date
    let lastError: RiotError?

    var body: some View {
        VStack(spacing: 2) {
            if let lastError {
                Label {
                    Text(lastError.shortMessage)
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.yellow)
                }
            }
            // Redraws once a minute so "5 min. ago" doesn't go stale while
            // the app stays open.
            TimelineView(.everyMinute) { _ in
                Text("Updated \(fetchedAt, format: .relative(presentation: .named, unitsStyle: .abbreviated))")
            }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    List {
        Section {
            Text("Games")
        } footer: {
            UpdatedFooter(fetchedAt: .now.addingTimeInterval(-3 * 3600), lastError: .offline)
        }
    }
}
