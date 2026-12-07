//
//  LeagueSnapshot.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// Everything the watch shows, saved as one file. The UI (and, in Phase 4,
/// the complications) read only this, never the network.
public struct LeagueSnapshot: Hashable, Codable, Sendable {
    /// Whose games these are, so a saved snapshot is never shown for
    /// a different account.
    public let puuid: String
    public let gameName: String
    public let tagLine: String
    public let summonerLevel: Int
    public let profileIconID: Int
    /// Data Dragon release the image URLs point at, e.g. "16.23.1".
    public let dataDragonVersion: String
    /// Newest first, at most 10.
    public let recentMatches: [MatchSummary]
    /// When Riot was last asked, even if nothing had changed.
    public var fetchedAt: Date

    public init(
        puuid: String,
        gameName: String,
        tagLine: String,
        summonerLevel: Int,
        profileIconID: Int,
        dataDragonVersion: String,
        recentMatches: [MatchSummary],
        fetchedAt: Date
    ) {
        self.puuid = puuid
        self.gameName = gameName
        self.tagLine = tagLine
        self.summonerLevel = summonerLevel
        self.profileIconID = profileIconID
        self.dataDragonVersion = dataDragonVersion
        self.recentMatches = recentMatches
        self.fetchedAt = fetchedAt
    }

    public var wins: Int { recentMatches.count(where: \.didWin) }
    public var losses: Int { recentMatches.count - wins }

    /// 0...1. Zero when there are no games yet.
    public var winRate: Double {
        recentMatches.isEmpty ? 0 : Double(wins) / Double(recentMatches.count)
    }

    /// Consecutive results matching the newest game, or nil with no games.
    public var streak: Streak? {
        guard let newest = recentMatches.first else { return nil }
        let length = recentMatches.prefix { $0.didWin == newest.didWin }.count
        return Streak(isWinning: newest.didWin, length: length)
    }
}

public struct Streak: Hashable, Sendable {
    public let isWinning: Bool
    public let length: Int

    public init(isWinning: Bool, length: Int) {
        self.isWinning = isWinning
        self.length = length
    }
}

extension LeagueSnapshot {
    /// Whether the newest game differs from `previous`'s, including when
    /// there was no previous snapshot. The complications show the newest
    /// game, so this is exactly when they need redrawing.
    public func newestMatchDiffers(from previous: LeagueSnapshot?) -> Bool {
        recentMatches.first?.id != previous?.recentMatches.first?.id
    }

    /// Games played since `previous` was saved, newest first: the ones
    /// worth a notification. Empty when there's nothing to compare with
    /// (first install, or another player's snapshot), so a first load never
    /// announces games you played weeks ago.
    public func matchesNewer(than previous: LeagueSnapshot?) -> [MatchSummary] {
        guard let previous, previous.puuid == puuid else { return [] }
        guard let lastSeen = previous.recentMatches.first else { return recentMatches }
        // Riot lists newest first, so everything above the last game we'd
        // seen is new. If it fell off the list, all of them are.
        return Array(recentMatches.prefix { $0.id != lastSeen.id })
    }
}
