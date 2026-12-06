//
//  RootView.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import SwiftUI

/// Two vertical pages, scrolled with the Digital Crown, inside one
/// navigation stack so any page can push a game's detail.
struct RootView: View {
    let snapshot: LeagueSnapshot

    var body: some View {
        NavigationStack {
            TabView {
                ProfilePage(snapshot: snapshot)
                RecentGamesPage(matches: snapshot.recentMatches)
            }
            .tabViewStyle(.verticalPage)
            .navigationDestination(for: MatchSummary.self) { match in
                GameDetailView(match: match)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Refresh", systemImage: "arrow.clockwise") {
                        // Phase 2: ask the model to refresh.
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

#Preview("Losing") {
    RootView(snapshot: .sampleLosing)
}
