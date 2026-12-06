//
//  LeagueSnapshot.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// Everything the watch app and its complications display.
/// Small on purpose: this is what gets cached and read at a glance.
nonisolated struct LeagueSnapshot: Hashable, Codable, Sendable {
    let gameName: String
    let tagLine: String
    let summonerLevel: Int
    let profileIconID: Int
    /// Data Dragon release the image URLs point at, e.g. "16.23.1".
    let dataDragonVersion: String
    /// Newest first, at most 10.
    let recentMatches: [MatchSummary]
    let fetchedAt: Date

    var wins: Int { recentMatches.count(where: \.didWin) }
    var losses: Int { recentMatches.count - wins }

    /// 0...1. Zero when there are no games yet.
    var winRate: Double {
        recentMatches.isEmpty ? 0 : Double(wins) / Double(recentMatches.count)
    }

    /// Consecutive results matching the newest game, or nil with no games.
    var streak: Streak? {
        guard let newest = recentMatches.first else { return nil }
        let length = recentMatches.prefix { $0.didWin == newest.didWin }.count
        return Streak(isWinning: newest.didWin, length: length)
    }
}

nonisolated struct Streak: Hashable, Sendable {
    let isWinning: Bool
    let length: Int
}
