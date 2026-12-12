//
//  RiotAPI.swift
//  LeagueCore
//
//  Created by Sebastian on 12/8/26.
//

import Foundation
import os

/// Riot's web API, for the iPhone app and the watch alike. NA only.
///
/// Each endpoint decodes into whatever type the caller asks for, so the
/// iPhone app can read a whole match while the watch decodes only the few
/// fields it shows. Every failure comes back as a `RiotError`.
public struct RiotAPI: Sendable {
    private let apiKey: String
    private let session: URLSession
    /// Per request.
    let timeout: TimeInterval

    private static let platform = URL(string: "https://na1.api.riotgames.com")!
    private static let regional = URL(string: "https://americas.api.riotgames.com")!

    /// In Console.app, filter on subsystem `cerf.MyLeague`.
    private static let log = Logger(subsystem: "cerf.MyLeague", category: "Network")

    /// - Parameter timeout: Seconds per request. The watch keeps the default
    ///   short, because a background refresh gets only a few seconds and a
    ///   slow request is better retried next time.
    public init(apiKey: String, timeout: TimeInterval = 8, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.timeout = timeout
        self.session = session
    }

    // MARK: - Endpoints

    /// The player with this Riot ID, such as "Tester" and "NA1".
    public func account<T: Decodable>(gameName: String, tagLine: String) async throws -> T {
        try await riot(
            Self.regional
                .appending(path: "riot/account/v1/accounts/by-riot-id")
                .appending(component: gameName)
                .appending(component: tagLine)
        )
    }

    public func summoner<T: Decodable>(puuid: String) async throws -> T {
        try await riot(Self.platform.appending(path: "lol/summoner/v4/summoners/by-puuid/\(puuid)"))
    }

    /// The player's most recent match IDs, newest first.
    public func matchIDs(puuid: String, count: Int) async throws -> [String] {
        try await riot(
            Self.regional
                .appending(path: "lol/match/v5/matches/by-puuid/\(puuid)/ids")
                .appending(queryItems: [URLQueryItem(name: "count", value: String(count))])
        )
    }

    /// A match exactly as Riot sends it, about 100 KB of JSON for ten
    /// players. For callers that save it, like `MatchArchive`.
    public func matchData(id: String) async throws -> Data {
        try await riotData(Self.regional.appending(path: "lol/match/v5/matches/\(id)"))
    }

    public func match<T: Decodable>(id: String) async throws -> T {
        try Self.decode(try await matchData(id: id))
    }

    /// The player's champion masteries, highest first. With `top`, only
    /// that many.
    public func championMasteries<T: Decodable>(puuid: String, top: Int? = nil) async throws -> [T] {
        let all = Self.platform.appending(path: "lol/champion-mastery/v4/champion-masteries/by-puuid/\(puuid)")
        guard let top else { return try await riot(all) }
        return try await riot(
            all.appending(path: "top").appending(queryItems: [URLQueryItem(name: "count", value: String(top))])
        )
    }

    public func championMastery<T: Decodable>(puuid: String, championID: Int) async throws -> T {
        try await riot(
            Self.platform.appending(
                path: "lol/champion-mastery/v4/champion-masteries/by-puuid/\(puuid)/by-champion/\(championID)"
            )
        )
    }

    // MARK: - Plumbing

    private func riot<T: Decodable>(_ url: URL) async throws -> T {
        try Self.decode(try await riotData(url))
    }

    private func riotData(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.setValue(apiKey, forHTTPHeaderField: "X-Riot-Token")
        return try await data(for: request)
    }

    /// Sends a request, counts it for the refresh log, and turns every
    /// failure into a `RiotError`. Also used for Data Dragon, which needs
    /// no key.
    func data(for request: URLRequest) async throws -> Data {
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
            return data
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
    }

    static func decode<T: Decodable>(_ data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw RiotError.decodingFailed
        }
    }
}
