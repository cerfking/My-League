//
//  Riot.swift
//  MyLeague
//
//  Created by Sebastian on 12/8/26.
//

import Foundation
import LeagueCore

/// How every screen reaches Riot: the same client and match archive the
/// watch's code is built on, from LeagueCore.
enum Riot {
    /// Longer than the watch's 8 seconds: the iPhone isn't racing a
    /// background-refresh deadline.
    static let api = RiotAPI(apiKey: AppConfiguration.riotAPIKey, timeout: 15)

    /// Every match the app has downloaded, kept on disk so each one comes
    /// from Riot once. Signing in again, or opening a teammate's profile,
    /// downloads only games it hasn't seen.
    static let matches = MatchArchive(
        api: api,
        directory: .cachesDirectory.appending(path: "Matches", directoryHint: .isDirectory)
    )

    /// How many recent games a match list shows.
    static let recentMatchCount = 50
}
