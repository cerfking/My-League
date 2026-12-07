//
//  RecentGames:RecentGamesPage.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// Page 2: the last 10 games. Tapping one pushes its detail.
struct RecentGamesPage: View {
    let matches: [MatchSummary]
    let fetchedAt: Date
    let lastError: RiotError?

    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    var body: some View {
        List {
            Section {
                ForEach(matches) { match in
                    // The value is handed to RootView's navigationDestination.
                    NavigationLink(value: match) {
                        MatchRow(match: match)
                    }
                    // A faint result color on each row, so wins and losses
                    // can be told apart while scrolling.
                    .listRowBackground(
                        Color.matchResult(won: match.didWin)
                            .opacity(isLuminanceReduced ? 0.1 : 0.25)
                            .clipShape(.rect(cornerRadius: 14))
                    )
                }
            } footer: {
                // Secondary detail: hidden in Always-On.
                if !isLuminanceReduced {
                    UpdatedFooter(fetchedAt: fetchedAt, lastError: lastError)
                }
            }
        }
        .navigationTitle("Recent")
    }
}

#Preview {
    NavigationStack {
        RecentGamesPage(
            matches: LeagueSnapshot.sample.recentMatches,
            fetchedAt: .now.addingTimeInterval(-600),
            lastError: nil
        )
    }
}
