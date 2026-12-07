//
//  RootView.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// Two vertical pages, scrolled with the Digital Crown, inside one
/// navigation stack so any page can push a game's detail.
struct RootView: View {
    let snapshot: LeagueSnapshot
    // Defaults keep `RootView(snapshot: .sample)` working in previews.
    var isRefreshing = false
    var lastError: RiotError? = nil
    var onRefresh: () -> Void = {}
    /// Debug builds only: see `LeagueModel.simulateNewGame()`.
    var onSimulateNewGame: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            TabView {
                ProfilePage(snapshot: snapshot)
                RecentGamesPage(
                    matches: snapshot.recentMatches,
                    fetchedAt: snapshot.fetchedAt,
                    lastError: lastError
                )
            }
            .tabViewStyle(.verticalPage)
            .navigationDestination(for: MatchSummary.self) { match in
                GameDetailView(match: match)
            }
            .toolbar {
                if let onSimulateNewGame {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Simulate New Game", systemImage: "ladybug", action: onSimulateNewGame)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if isRefreshing {
                        ProgressView()
                    } else {
                        Button("Refresh", systemImage: "arrow.clockwise", action: onRefresh)
                    }
                }
            }
        }
        // Every image URL below this point uses the snapshot's game version.
        .environment(\.dataDragon, DataDragon(version: snapshot.dataDragonVersion))
    }
}

#Preview("Winning") {
    RootView(snapshot: .sample)
}

#Preview("Losing, offline") {
    RootView(snapshot: .sampleLosing, lastError: .offline)
}

#Preview("Refreshing") {
    RootView(snapshot: .sample, isRefreshing: true)
}

#Preview("Always-On") {
    RootView(snapshot: .sample)
        .environment(\.isLuminanceReduced, true)
}
