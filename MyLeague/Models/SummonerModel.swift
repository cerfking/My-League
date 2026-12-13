//
//  SummonerModel.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/22.
//

import Foundation
import os
struct SummonerData: Codable {
    let data: [String: Summoner]
}

struct Summoner: Codable {
    let id: String
    let name: String
    let description: String
    let tooltip: String
    let maxrank: Int
    let cooldown: [Float]
    let cooldownBurn: String
    let cost: [Int]
    let costBurn: String
    
    let key: String
    let summonerLevel: Int
}
final class SummonerModel {
    private let versionManager: VersionManager
    /// Summoner spells by their numeric key ("4" is Flash).
    private let cache: DataDragonCache<[String: Summoner]>

    init(versionManager: VersionManager, dataDragonService: DataDragonService = .shared) {
        self.versionManager = versionManager
        self.cache = DataDragonCache { version, locale in
            let data = try await dataDragonService.getSummonerSpells(version: version, locale: locale)
            return Dictionary(uniqueKeysWithValues: data.data.values.map { ($0.key, $0) })
        }
    }

    func getSummonerFromKey(key: String) async -> Summoner? {
        do {
            let version = await versionManager.version
            return try await cache.value(version: version, locale: DataDragonLocale.current)[key]
        } catch {
            Logger.data.error("Couldn't load summoner spells: \(String(describing: error))")
            return nil
        }
    }
}
