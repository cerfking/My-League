//
//  MyLeagueWatchApp.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import SwiftUI

@main
struct MyLeagueWatchApp: App {
    var body: some Scene {
        WindowGroup {
            // Phase 1 runs on sample data. Phase 2 swaps in a model
            // that loads the cached snapshot and refreshes from Riot.
            RootView(snapshot: .sample)
        }
    }
}
