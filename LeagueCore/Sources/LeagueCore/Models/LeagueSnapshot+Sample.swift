//
//  LeagueSnapshot+Sample.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

// Hand-made data for Phase 1 and for previews.
// It lives outside "Preview Content" because the Phase 1 app runs on it.
// Champion keys and item IDs are real, checked against Data Dragon 16.23.1,
// so the images load.

extension LeagueSnapshot {
    /// 6 wins, 4 losses, currently on a 3-game win streak.
    public static let sample = LeagueSnapshot(
        puuid: "sample-puuid",
        gameName: "Summoner",
        tagLine: "NA1",
        summonerLevel: 412,
        profileIconID: 29,
        dataDragonVersion: "16.23.1",
        recentMatches: [
            .sample("Ahri", 8, 2, 10, won: true, minutes: 31, hoursAgo: 1, cs: 232, gold: 13_450,
                    items: [6655, 3020, 4645, 3089, 3157, 0, 3340]),
            .sample("Jinx", 12, 4, 7, won: true, minutes: 28, hoursAgo: 2, cs: 248, gold: 14_820,
                    items: [3031, 3006, 3094, 3046, 3072, 3036, 3363]),
            .sample("Thresh", 1, 3, 19, won: true, minutes: 35, hoursAgo: 3, cs: 38, gold: 9_120,
                    items: [3877, 3009, 3190, 3109, 3050, 0, 3364]),
            .sample("LeeSin", name: "Lee Sin", 4, 7, 5, won: false, minutes: 26, hoursAgo: 20, cs: 141, gold: 9_840,
                    items: [6692, 3047, 3071, 6333, 0, 0, 3364]),
            .sample("Lux", 6, 5, 14, won: true, mode: "ARAM", queue: "ARAM", minutes: 19, hoursAgo: 21, cs: 41, gold: 11_230,
                    items: [6655, 3020, 3089, 4645, 3135, 0, 0]),
            .sample("Yasuo", 3, 9, 2, won: false, minutes: 24, hoursAgo: 22, cs: 168, gold: 8_730,
                    items: [6675, 3006, 3031, 0, 0, 0, 3340]),
            .sample("Ezreal", 9, 3, 6, won: true, minutes: 33, hoursAgo: 44, cs: 262, gold: 14_100,
                    items: [3508, 3158, 3161, 6694, 6333, 0, 3363]),
            .sample("Garen", 5, 6, 3, won: false, minutes: 29, hoursAgo: 46, cs: 189, gold: 10_560,
                    items: [6610, 3047, 3053, 3742, 0, 0, 3340]),
            .sample("Leona", 2, 4, 16, won: true, minutes: 38, hoursAgo: 70, cs: 45, gold: 10_230,
                    items: [3869, 3111, 3190, 3075, 3109, 0, 3364]),
            .sample("Vi", 7, 8, 9, won: false, minutes: 30, hoursAgo: 72, cs: 160, gold: 11_050,
                    items: [3071, 3047, 6333, 3053, 0, 0, 3364]),
        ],
        fetchedAt: .now
    )

    /// Same player after a bad night: 2-game losing streak, red tint.
    public static let sampleLosing = LeagueSnapshot(
        puuid: "sample-puuid",
        gameName: "Summoner",
        tagLine: "NA1",
        summonerLevel: 412,
        profileIconID: 29,
        dataDragonVersion: "16.23.1",
        recentMatches: [
            .sample("Yasuo", 2, 11, 3, won: false, minutes: 27, hoursAgo: 1, cs: 152, gold: 7_900,
                    items: [6675, 3006, 0, 0, 0, 0, 3340]),
            .sample("Zed", 5, 8, 2, won: false, minutes: 25, hoursAgo: 2, cs: 171, gold: 8_800,
                    items: [3142, 3047, 3814, 0, 0, 0, 3340]),
        ] + sample.recentMatches.prefix(8),
        fetchedAt: .now
    )
}

extension MatchSummary {
    fileprivate static func sample(
        _ championKey: String,
        name: String? = nil,
        _ kills: Int,
        _ deaths: Int,
        _ assists: Int,
        won: Bool,
        mode: String = "CLASSIC",
        queue: String = "Ranked Solo",
        minutes: Int,
        hoursAgo: Double,
        cs: Int,
        gold: Int,
        items: [Int]
    ) -> MatchSummary {
        MatchSummary(
            id: "NA1_SAMPLE_\(championKey)_\(Int(hoursAgo))",
            championKey: championKey,
            championName: name ?? championKey,
            kills: kills,
            deaths: deaths,
            assists: assists,
            didWin: won,
            gameMode: mode,
            queueName: queue,
            creepScore: cs,
            goldEarned: gold,
            items: items,
            duration: .seconds(minutes * 60 + 17),
            endDate: .now.addingTimeInterval(-hoursAgo * 3600)
        )
    }
}
