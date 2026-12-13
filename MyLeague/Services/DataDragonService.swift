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

    /// Files under /cdn/<version>/ never change, so a saved copy is always
    /// good, and they're served from disk after the first download. The cache
    /// is sized for championFull.json (1.4 MB): URLCache skips any response
    /// bigger than about 5% of its disk space.
    private static let cachingSession: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(
            memoryCapacity: 0,
            diskCapacity: 64 * 1024 * 1024,
            directory: .cachesDirectory.appending(path: "DataDragon", directoryHint: .isDirectory)
        )
        return URLSession(configuration: configuration)
    }()

    init(session: URLSession = cachingSession) {
        self.session = session
    }

    func getLatestVersion() async throws -> String {
        // Changes every patch, so this one always asks the server.
        let versions: [String] = try await get(path: "/api/versions.json", cachePolicy: .reloadIgnoringLocalCacheData)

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

    private func get<T: Decodable>(
        path: String,
        cachePolicy: URLRequest.CachePolicy = .returnCacheDataElseLoad
    ) async throws -> T {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw MLError.invalidURL
        }

        components.path = path

        guard let url = components.url else {
            throw MLError.invalidURL
        }

        let (data, response) = try await session.data(for: URLRequest(url: url, cachePolicy: cachePolicy))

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

// MARK: - Cache

/// Loads a Data Dragon file once per version and locale, and shares it with
/// every caller. Many match cards ask at the same moment, so the cache is an
/// actor (no two writes at once) and callers that arrive during a download
/// wait for that download instead of starting their own.
actor DataDragonCache<Value: Sendable> {
    private let load: @Sendable (_ version: String, _ locale: String) async throws -> Value

    private var stored: (key: String, value: Value)?
    private var inFlight: (key: String, task: Task<Value, Error>)?

    init(load: @escaping @Sendable (_ version: String, _ locale: String) async throws -> Value) {
        self.load = load
    }

    func value(version: String, locale: String) async throws -> Value {
        let key = "\(version)|\(locale)"

        if let stored, stored.key == key {
            return stored.value
        }
        if let inFlight, inFlight.key == key {
            return try await inFlight.task.value
        }

        let load = self.load
        let task = Task { try await load(version, locale) }
        inFlight = (key, task)
        defer {
            if inFlight?.key == key { inFlight = nil }
        }

        let value = try await task.value
        stored = (key, value)
        return value
    }
}

enum DataDragonLocale {
    /// The Data Dragon locale that matches the app's language.
    static var current: String {
        Locale.current.language.languageCode?.identifier == "zh" ? "zh_CN" : "en_US"
    }
}
