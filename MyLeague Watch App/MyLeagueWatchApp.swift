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
            // In the App Group, so the complications can read it too.
            store: WatchShared.snapshotStore
        )
    )
    private let phone = WatchSessionManager()

    init() {
        // As early as possible, so a Riot ID sent while the app was closed
        // arrives quickly. `init` runs once per launch.
        phone.activate()
    }

    var body: some Scene {
        WindowGroup {
            LeagueScreen(model: model)
                // All AsyncImages in the app load through one small cache.
                .asyncImageURLSession(ImageLoading.session)
                // Runs once when the window appears: cached data, then refresh.
                .task { await model.start() }
                // Runs for as long as the app does, handling each Riot ID
                // the iPhone sends, on the main actor.
                .task {
                    for await player in phone.players {
                        await model.signIn(as: player)
                    }
                }
        }
    }
}
