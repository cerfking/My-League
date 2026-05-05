//
//  RiotAPIClient.swift
//  MyLeague
//
//  Created by Codex on 2026/04/29.
//

import Foundation

struct RiotAPIConfiguration {
    let apiKey: String
    let regionalBaseURL: URL
    let platformBaseURL: URL

    static let live = RiotAPIConfiguration(
        apiKey: AppConfiguration.riotAPIKey,
        regionalBaseURL: URL(string: "https://americas.api.riotgames.com")!,
        platformBaseURL: URL(string: "https://na1.api.riotgames.com")!
    )
}

final class RiotAPIClient {
    static let shared = RiotAPIClient()

    private let configuration: RiotAPIConfiguration
    private let session: URLSession
    private let decoder = JSONDecoder()

    init(configuration: RiotAPIConfiguration = .live, session: URLSession = .shared) {
        self.configuration = configuration
        self.session = session
    }

    func getAccount(gameName: String, tagLine: String) async throws -> AccountDto {
        try await get(
            baseURL: configuration.regionalBaseURL,
            path: "/riot/account/v1/accounts/by-riot-id/\(gameName)/\(tagLine)"
        )
    }

    func getSummoner(puuid: String) async throws -> SummonerDTO {
        try await get(
            baseURL: configuration.platformBaseURL,
            path: "/lol/summoner/v4/summoners/by-puuid/\(puuid)"
        )
    }

    func getMatchIds(puuid: String, start: Int = 0, count: Int = 50) async throws -> [String] {
        try await get(
            baseURL: configuration.regionalBaseURL,
            path: "/lol/match/v5/matches/by-puuid/\(puuid)/ids",
            queryItems: [
                URLQueryItem(name: "start", value: String(start)),
                URLQueryItem(name: "count", value: String(count))
            ]
        )
    }

    func getMatch(matchId: String) async throws -> MatchDto {
        try await get(
            baseURL: configuration.regionalBaseURL,
            path: "/lol/match/v5/matches/\(matchId)"
        )
    }

    func getChampionMasteries(puuid: String, count: Int? = nil) async throws -> [ChampionMasteryDto] {
        let queryItems = count.map { [URLQueryItem(name: "count", value: String($0))] } ?? []
        let path = count == nil
            ? "/lol/champion-mastery/v4/champion-masteries/by-puuid/\(puuid)"
            : "/lol/champion-mastery/v4/champion-masteries/by-puuid/\(puuid)/top"

        return try await get(
            baseURL: configuration.platformBaseURL,
            path: path,
            queryItems: queryItems
        )
    }

    func getChampionMastery(puuid: String, championId: String) async throws -> ChampionMasteryDto {
        try await get(
            baseURL: configuration.platformBaseURL,
            path: "/lol/champion-mastery/v4/champion-masteries/by-puuid/\(puuid)/by-champion/\(championId)"
        )
    }

    private func get<T: Decodable>(
        baseURL: URL,
        path: String,
        queryItems: [URLQueryItem] = []
    ) async throws -> T {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw MLError.invalidURL
        }

        components.path = path
        components.queryItems = queryItems.isEmpty ? nil : queryItems

        guard let url = components.url else {
            throw MLError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue(configuration.apiKey, forHTTPHeaderField: "X-Riot-Token")

        let (data, response) = try await session.data(for: request)

        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw MLError.responseError
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw MLError.decodeError
        }
    }
}
