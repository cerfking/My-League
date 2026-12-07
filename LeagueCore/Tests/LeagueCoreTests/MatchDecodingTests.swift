//
//  MatchDecodingTests.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import Testing
@testable import LeagueCore

@Suite("Decoding a match")
struct MatchDecodingTests {
    @Test func picksMyPlayerOutOfTheTen() throws {
        let summary = try #require(
            Fixtures.match().summary(for: Fixtures.myPUUID, champions: Fixtures.champions)
        )

        #expect(summary.id == "NA1_100")
        #expect(summary.championKey == "LeeSin")
        #expect(summary.championName == "Lee Sin")
        #expect((summary.kills, summary.deaths, summary.assists) == (7, 3, 11))
        #expect(summary.didWin)
        #expect(summary.queueName == "Ranked Solo")
        // Lane minions plus jungle monsters.
        #expect(summary.creepScore == 193)
        #expect(summary.items == [6692, 3047, 3071, 6333, 0, 0, 3364])
        #expect(summary.duration == .seconds(1877))
        #expect(summary.endDate == Date(timeIntervalSince1970: 1_764_951_900))
    }

    @Test func returnsNilWhenIWasntInTheGame() {
        #expect(Fixtures.match().summary(for: "stranger", champions: Fixtures.champions) == nil)
    }

    @Test func fallsBackToRiotsNameForAnUnknownChampion() throws {
        let summary = try #require(Fixtures.match().summary(for: Fixtures.myPUUID, champions: [:]))
        #expect(summary.championKey == "LeeSin")
        #expect(summary.championName == "LeeSin")
    }

    @Test func championListIsKeyedByNumericID() throws {
        let json = Data("""
        {"data": {"LeeSin": {"id": "LeeSin", "key": "64", "name": "Lee Sin", "title": "the Blind Monk"}}}
        """.utf8)
        let list = try JSONDecoder().decode(ChampionListDTO.self, from: json)
        #expect(list.byChampionID == [64: Champion(key: "LeeSin", name: "Lee Sin")])
    }
}
