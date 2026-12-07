//
//  Fixtures.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
@testable import LeagueCore

enum Fixtures {
    static let myPUUID = "me-puuid"
    static let player = PlayerIdentity(gameName: "Tester", tagLine: "NA1", puuid: myPUUID)

    /// The shape of a real match-v5 response, cut down to two players.
    /// The extra fields ("challenges", "gameVersion", "teams"...) are there
    /// on purpose: decoding must skip what it doesn't need.
    static func matchJSON(id: String = "NA1_100", iWon: Bool = true) -> Data {
        """
        {
          "metadata": { "dataVersion": "2", "matchId": "\(id)", "participants": ["someone-else", "\(myPUUID)"] },
          "info": {
            "gameCreation": 1764950000000,
            "gameDuration": 1877,
            "gameEndTimestamp": 1764951900000,
            "gameMode": "CLASSIC",
            "gameVersion": "16.23.712.4321",
            "queueId": 420,
            "participants": [
              {
                "puuid": "someone-else", "championId": 103, "championName": "Ahri",
                "kills": 1, "deaths": 9, "assists": 2, "win": \(!iWon),
                "totalMinionsKilled": 120, "neutralMinionsKilled": 0, "goldEarned": 7000,
                "item0": 1, "item1": 2, "item2": 3, "item3": 4, "item4": 5, "item5": 6, "item6": 3340,
                "challenges": { "kda": 0.33 }
              },
              {
                "puuid": "\(myPUUID)", "championId": 64, "championName": "LeeSin",
                "kills": 7, "deaths": 3, "assists": 11, "win": \(iWon),
                "totalMinionsKilled": 41, "neutralMinionsKilled": 152, "goldEarned": 12450,
                "item0": 6692, "item1": 3047, "item2": 3071, "item3": 6333, "item4": 0, "item5": 0, "item6": 3364,
                "challenges": { "kda": 6.0 }, "riotIdGameName": "Tester", "riotIdTagline": "NA1"
              }
            ],
            "teams": []
          }
        }
        """.data(using: .utf8)!
    }

    static func match(id: String = "NA1_100", iWon: Bool = true) -> MatchDTO {
        try! JSONDecoder().decode(MatchDTO.self, from: matchJSON(id: id, iWon: iWon))
    }

    static let champions: [Int: Champion] = [
        64: Champion(key: "LeeSin", name: "Lee Sin"),
        103: Champion(key: "Ahri", name: "Ahri"),
    ]

    /// A bare game with only the result filled in, for stats tests.
    static func summary(_ id: String, won: Bool) -> MatchSummary {
        MatchSummary(
            id: id, championKey: "Ahri", championName: "Ahri",
            kills: 0, deaths: 0, assists: 0, didWin: won,
            gameMode: "CLASSIC", queueName: "Ranked Solo",
            creepScore: 0, goldEarned: 0, items: Array(repeating: 0, count: 7),
            duration: .seconds(1800), endDate: .now
        )
    }

    /// A store in a new, empty temporary folder.
    static func emptyStore() -> SnapshotStore {
        SnapshotStore(directory: URL.temporaryDirectory.appending(path: UUID().uuidString))
    }
}

/// Stands in for Riot. Answers from `matchIDsOnServer` and counts every call.
/// An actor, because the repository calls it from several tasks at once.
actor FakeRiotService: RiotService {
    /// What Riot "has", newest first.
    private(set) var matchIDsOnServer: [String]
    /// When set, every call throws it.
    private(set) var failure: RiotError?

    private(set) var matchIDCalls = 0
    private(set) var matchCalls = 0
    private(set) var otherCalls = 0
    var totalCalls: Int { matchIDCalls + matchCalls + otherCalls }

    init(matchIDs: [String]) {
        matchIDsOnServer = matchIDs
    }

    func playNewGame(id: String) {
        matchIDsOnServer.insert(id, at: 0)
    }

    func fail(with error: RiotError) {
        failure = error
    }

    func summoner(puuid: String) async throws -> SummonerDTO {
        otherCalls += 1
        if let failure { throw failure }
        return SummonerDTO(profileIconId: 29, summonerLevel: 100)
    }

    func matchIDs(puuid: String, count: Int) async throws -> [String] {
        matchIDCalls += 1
        if let failure { throw failure }
        return Array(matchIDsOnServer.prefix(count))
    }

    func match(id: String) async throws -> MatchDTO {
        matchCalls += 1
        if let failure { throw failure }
        return Fixtures.match(id: id)
    }

    func latestDataDragonVersion() async throws -> String {
        otherCalls += 1
        if let failure { throw failure }
        return "16.23.1"
    }

    func champions(version: String) async throws -> [Int: Champion] {
        otherCalls += 1
        if let failure { throw failure }
        return Fixtures.champions
    }
}
