//
//  DataDragonService.swift
//  MyLeague
//
//  Created by Sebastian on 4/29/26.
//

import Foundation

final class DataDragonService {
    static let shared = DataDragonService()

    private let baseURL = URL(string: "https://ddragon.leagueoflegends.com")!
    private let session: URLSession
    private let decoder = JSONDecoder()

    init(session: URLSession = .shared) {
        self.session = session
    }

    func getLatestVersion() async throws -> String {
        let versions: [String] = try await get(path: "/api/versions.json")

        guard let latestVersion = versions.first else {
            throw MLError.decodeError
        }

        return latestVersion
    }

    func getChampionFull(version: String, locale: String) async throws -> ChampionData {
        try await get(path: "/cdn/\(version)/data/\(locale)/championFull.json")
    }

    func getRunes(version: String, locale: String) async throws -> [RuneReforged] {
        try await get(path: "/cdn/\(version)/data/\(locale)/runesReforged.json")
    }

    func getItems(version: String, locale: String) async throws -> ItemData {
        try await get(path: "/cdn/\(version)/data/\(locale)/item.json")
    }

    func getSummonerSpells(version: String, locale: String) async throws -> SummonerData {
        try await get(path: "/cdn/\(version)/data/\(locale)/summoner.json")
    }

    private func get<T: Decodable>(path: String) async throws -> T {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw MLError.invalidURL
        }

        components.path = path

        guard let url = components.url else {
            throw MLError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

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
