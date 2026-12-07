//
//  RiotService.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import os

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

/// The real thing, over URLSession. NA only, like the iPhone app.
struct LiveRiotService: RiotService {
    let apiKey: String
    var session: URLSession = .shared

    private static let platform = URL(string: "https://na1.api.riotgames.com")!
    private static let regional = URL(string: "https://americas.api.riotgames.com")!
    private static let dataDragon = URL(string: "https://ddragon.leagueoflegends.com")!

    /// Short, because a background refresh gets only a few seconds. A
    /// request this slow is better given up on and retried next time.
    private static let timeout: TimeInterval = 8

    private static let log = Logger(subsystem: "cerf.MyLeague", category: "Network")

    func summoner(puuid: String) async throws -> SummonerDTO {
        try await riot(Self.platform.appending(path: "lol/summoner/v4/summoners/by-puuid/\(puuid)"))
    }

    func matchIDs(puuid: String, count: Int) async throws -> [String] {
        try await riot(
            Self.regional
                .appending(path: "lol/match/v5/matches/by-puuid/\(puuid)/ids")
                .appending(queryItems: [URLQueryItem(name: "count", value: String(count))])
        )
    }

    func match(id: String) async throws -> MatchDTO {
        try await riot(Self.regional.appending(path: "lol/match/v5/matches/\(id)"))
    }

    func latestDataDragonVersion() async throws -> String {
        let url = Self.dataDragon.appending(path: "api/versions.json")
        let versions: [String] = try await get(URLRequest(url: url, timeoutInterval: Self.timeout))
        guard let latest = versions.first else { throw RiotError.decodingFailed }
        return latest
    }

    func champions(version: String) async throws -> [Int: Champion] {
        let url = Self.dataDragon.appending(path: "cdn/\(version)/data/en_US/champion.json")
        // The version is in the URL, so the file never changes: any cached
        // copy is good. It's downloaded about once per patch.
        let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: Self.timeout)
        let list: ChampionListDTO = try await get(request)
        return list.byChampionID
    }

    // MARK: - Plumbing

    private func riot<T: Decodable>(_ url: URL) async throws -> T {
        var request = URLRequest(url: url, timeoutInterval: Self.timeout)
        request.setValue(apiKey, forHTTPHeaderField: "X-Riot-Token")
        return try await get(request)
    }

    private func get<T: Decodable>(_ request: URLRequest) async throws -> T {
        RequestCounter.current?.increment()
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .cancelled {
            // The caller went away (e.g. the view's task was cancelled).
            // That's not "offline", so don't show it as an error.
            throw CancellationError()
        } catch is URLError {
            throw RiotError.offline
        }

        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        // The host only: the path can contain the player's puuid.
        Self.log.debug("\(request.url?.host() ?? "?", privacy: .public) \(status)")
        switch status {
        case 200:
            break
        case 401, 403:
            throw RiotError.keyRejected
        case 404:
            throw RiotError.notFound
        case 429:
            let seconds = (response as? HTTPURLResponse)?
                .value(forHTTPHeaderField: "Retry-After")
                .flatMap { Int($0) }
            throw RiotError.rateLimited(retryAfter: seconds.map { .seconds($0) })
        default:
            throw RiotError.badResponse(status: status)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw RiotError.decodingFailed
        }
    }
}
