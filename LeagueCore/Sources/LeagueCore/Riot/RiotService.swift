//
//  RiotService.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// Every network call the repository makes. A protocol so tests can swap
/// in a fake that counts calls, with no network.
/// Data Dragon is Riot's too, so it's here as well: one fake covers all.
protocol RiotService: Sendable {
    func summoner(puuid: String) async throws -> SummonerDTO
    /// Newest first.
    func matchIDs(puuid: String, count: Int) async throws -> [String]
    func match(id: String) async throws -> MatchDTO
    /// e.g. "16.23.1".
    func latestDataDragonVersion() async throws -> String
    /// Keyed by numeric champion ID.
    func champions(version: String) async throws -> [Int: Champion]
}

/// The real thing: `RiotAPI`, decoding the slim models the watch shows,
/// plus the two Data Dragon files the repository needs.
struct LiveRiotService: RiotService {
    let api: RiotAPI

    private static let dataDragon = URL(string: "https://ddragon.leagueoflegends.com")!

    init(apiKey: String) {
        api = RiotAPI(apiKey: apiKey)
    }

    func summoner(puuid: String) async throws -> SummonerDTO {
        try await api.summoner(puuid: puuid)
    }

    func matchIDs(puuid: String, count: Int) async throws -> [String] {
        try await api.matchIDs(puuid: puuid, count: count)
    }

    func match(id: String) async throws -> MatchDTO {
        try await api.match(id: id)
    }

    func latestDataDragonVersion() async throws -> String {
        let url = Self.dataDragon.appending(path: "api/versions.json")
        let versions: [String] = try RiotAPI.decode(
            try await api.data(for: URLRequest(url: url, timeoutInterval: api.timeout))
        )
        guard let latest = versions.first else { throw RiotError.decodingFailed }
        return latest
    }

    func champions(version: String) async throws -> [Int: Champion] {
        let url = Self.dataDragon.appending(path: "cdn/\(version)/data/en_US/champion.json")
        // The version is in the URL, so the file never changes: any cached
        // copy is good. It's downloaded about once per patch.
        let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: api.timeout)
        let list: ChampionListDTO = try RiotAPI.decode(try await api.data(for: request))
        return list.byChampionID
    }
}
