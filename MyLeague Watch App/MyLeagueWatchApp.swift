//
//  MyLeagueWatchApp.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

@main
struct MyLeagueWatchApp: App {
    @State private var model = LeagueModel(
        repository: LeagueRepository(
            apiKey: AppConfiguration.riotAPIKey,
            store: SnapshotStore(directory: .applicationSupportDirectory)
        ),
        player: AppConfiguration.player
    )

    var body: some Scene {
        WindowGroup {
            LeagueScreen(model: model)
                // All AsyncImages in the app load through one small cache.
                .asyncImageURLSession(ImageLoading.session)
                // Runs once when the window appears: cached data, then refresh.
                .task { await model.start() }
        }
    }
}
