//
//  RecentGames:RecentGamesPage.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import SwiftUI

/// Page 2: the last 10 games. Tapping one pushes its detail.
struct RecentGamesPage: View {
    let matches: [MatchSummary]

    var body: some View {
        List(matches) { match in
            // The value is handed to RootView's navigationDestination.
            NavigationLink(value: match) {
                MatchRow(match: match)
            }
            // A faint result color on each row, so wins and losses
            // can be told apart while scrolling.
            .listRowBackground(
                Color.matchResult(won: match.didWin)
                    .opacity(0.25)
                    .clipShape(.rect(cornerRadius: 14))
            )
        }
        .navigationTitle("Recent")
    }
}

#Preview {
    NavigationStack {
        RecentGamesPage(matches: LeagueSnapshot.sample.recentMatches)
    }
}
