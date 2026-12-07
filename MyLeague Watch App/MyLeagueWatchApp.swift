//
//  MyLeagueWatchApp.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import os
import SwiftUI
import UserNotifications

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
    private let notificationPresenter = NotificationPresenter()

    init() {
        // As early as possible, so a Riot ID sent while the app was closed
        // arrives quickly. `init` runs once per launch.
        phone.activate()
        // The delegate is a weak reference, so the App keeps the object.
        UNUserNotificationCenter.current().delegate = notificationPresenter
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
        // watchOS wakes the app here for the refresh BackgroundRefresh
        // scheduled. The work must finish within a few seconds; if it
        // doesn't, the system cancels this task, which cancels the requests.
        .backgroundTask(.appRefresh(BackgroundRefresh.identifier)) { [model] in
            BackgroundRefresh.log.notice("Woken for a background refresh")
            await model.refresh()
        }
    }
}
