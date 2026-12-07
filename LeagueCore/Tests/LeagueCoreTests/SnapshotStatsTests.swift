//
//  SnapshotStatsTests.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Testing
@testable import LeagueCore

@Suite("Win rate and streak")
struct SnapshotStatsTests {
    /// Results newest first, like the snapshot stores them.
    static let cases: [(results: [Bool], winRate: Double, streak: Streak?)] = [
        ([true, true, true], 1.0, Streak(isWinning: true, length: 3)),
        ([false, false], 0.0, Streak(isWinning: false, length: 2)),
        ([true, true, false, true], 0.75, Streak(isWinning: true, length: 2)),
        ([], 0.0, nil),
    ]

    // One test, run once per case; each shows up separately in the report.
    @Test(arguments: cases)
    func stats(results: [Bool], winRate: Double, streak: Streak?) {
        let snapshot = Self.snapshot(results)
        #expect(snapshot.winRate == winRate)
        #expect(snapshot.streak == streak)
        #expect(snapshot.wins + snapshot.losses == results.count)
    }

    static func snapshot(_ results: [Bool]) -> LeagueSnapshot {
        LeagueSnapshot(
            puuid: Fixtures.myPUUID, gameName: "Tester", tagLine: "NA1",
            summonerLevel: 1, profileIconID: 1, dataDragonVersion: "16.23.1",
            recentMatches: results.enumerated().map { Fixtures.summary("NA1_\($0.offset)", won: $0.element) },
            fetchedAt: .now
        )
    }
}
