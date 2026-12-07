//
//  MatchSummary.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// One game from your side of it, with only what the watch shows.
public struct MatchSummary: Identifiable, Hashable, Codable, Sendable {
    /// Riot's match ID, e.g. "NA1_5123456789". Stable, so it's the identity.
    public let id: String
    /// Data Dragon's key, used in image URLs: "LeeSin".
    public let championKey: String
    /// What people read: "Lee Sin".
    public let championName: String
    public let kills: Int
    public let deaths: Int
    public let assists: Int
    public let didWin: Bool
    /// Riot's raw mode: "CLASSIC", "ARAM", "CHERRY" (Arena). Picks the map icon.
    public let gameMode: String
    /// Display name of the queue: "Ranked Solo", "ARAM".
    public let queueName: String
    public let creepScore: Int
    public let goldEarned: Int
    /// Always 7 slots, Riot's item0...item6. 0 means empty; the last is the trinket.
    public let items: [Int]
    public let duration: Duration
    public let endDate: Date

    // A struct's automatic memberwise init is internal, so code outside
    // this package can't call it. A public type needs a public init.
    public init(
        id: String,
        championKey: String,
        championName: String,
        kills: Int,
        deaths: Int,
        assists: Int,
        didWin: Bool,
        gameMode: String,
        queueName: String,
        creepScore: Int,
        goldEarned: Int,
        items: [Int],
        duration: Duration,
        endDate: Date
    ) {
        self.id = id
        self.championKey = championKey
        self.championName = championName
        self.kills = kills
        self.deaths = deaths
        self.assists = assists
        self.didWin = didWin
        self.gameMode = gameMode
        self.queueName = queueName
        self.creepScore = creepScore
        self.goldEarned = goldEarned
        self.items = items
        self.duration = duration
        self.endDate = endDate
    }

    /// (kills + assists) / deaths, treating zero deaths as one.
    public var kdaRatio: Double {
        Double(kills + assists) / Double(max(deaths, 1))
    }
}
