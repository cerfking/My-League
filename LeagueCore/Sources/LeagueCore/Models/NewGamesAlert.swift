//
//  NewGamesAlert.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// The notification for games found by a refresh: "Victory" over
/// "Ahri 8/2/10 · 31 min". Several games make one notification, not a pile.
public struct NewGamesAlert: Equatable, Sendable {
    public let title: String
    public let body: String
    /// The newest game's ID. Used as the notification's identifier, so the
    /// same game announced twice replaces the first notification.
    public let id: String

    /// nil when there's nothing new. `newGames` is newest first, as
    /// `LeagueSnapshot.matchesNewer(than:)` returns them.
    public init?(newGames: [MatchSummary]) {
        guard let newest = newGames.first else { return nil }
        let result = newest.didWin ? "Victory" : "Defeat"
        let minutes = Int(newest.duration.components.seconds) / 60
        let line = "\(newest.championName) \(newest.kills)/\(newest.deaths)/\(newest.assists) · \(minutes) min"

        if newGames.count == 1 {
            title = result
            body = line
        } else {
            let wins = newGames.count(where: \.didWin)
            title = "\(newGames.count) new games: \(wins)W \(newGames.count - wins)L"
            body = "Latest: \(result) · \(line)"
        }
        id = newest.id
    }
}
