//
//  MatchSummary.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// One finished game, reduced to the fields the watch shows.
///
/// `nonisolated` because this target makes everything `@MainActor` by
/// default. Plain data should be usable from any thread, so it can be
/// decoded off the main actor and moved into `LeagueCore` in Phase 2.
nonisolated struct MatchSummary: Identifiable, Hashable, Codable, Sendable {
    /// Riot's match ID, e.g. "NA1_5123456789". Stable, so it's the identity.
    let id: String
    /// Data Dragon's key, used in image URLs: "LeeSin".
    let championKey: String
    /// What people read: "Lee Sin".
    let championName: String
    let kills: Int
    let deaths: Int
    let assists: Int
    let didWin: Bool
    /// Riot's raw mode: "CLASSIC", "ARAM", "CHERRY" (Arena). Picks the map icon.
    let gameMode: String
    /// Display name of the queue: "Ranked Solo", "ARAM".
    let queueName: String
    let creepScore: Int
    let goldEarned: Int
    /// Always 7 slots, Riot's item0...item6. 0 means empty; the last is the trinket.
    let items: [Int]
    let duration: Duration
    let endDate: Date

    /// (kills + assists) / deaths, treating zero deaths as one.
    var kdaRatio: Double {
        Double(kills + assists) / Double(max(deaths, 1))
    }
}
