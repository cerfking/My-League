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
class SummonerModel {
    private let versionManager: VersionManager
    private let dataDragonService: DataDragonService

    private var cachedSummonerData: SummonerData?
    private var cachedVersion: String?
    private var cachedLocale: String?
    private var cachedSummonerByKey: [String: Summoner] = [:]

    private var currentLocale: String {
        let languageCode = Locale.current.language.languageCode?.identifier
        return languageCode == "zh" ? "zh_CN" : "en_US"
    }

    init(versionManager: VersionManager, dataDragonService: DataDragonService = .shared) {
        self.versionManager = versionManager
        self.dataDragonService = dataDragonService
    }

    private func loadIfNeeded() async throws {
        let locale = currentLocale
        let version = await MainActor.run {
            versionManager.version
        }

        if cachedSummonerData != nil,
           cachedVersion == version,
           cachedLocale == locale {
            return
        }

        let summonerData = try await dataDragonService.getSummonerSpells(
            version: version,
            locale: locale
        )

        cachedSummonerData = summonerData
        cachedVersion = version
        cachedLocale = locale
        cachedSummonerByKey = Dictionary(
            uniqueKeysWithValues: summonerData.data.values.map { ($0.key, $0) }
        )
    }

    func getSummonerFromKey(key: String) async -> Summoner? {
        do {
            try await loadIfNeeded()
            return cachedSummonerByKey[key]
        } catch {
            Logger.data.error("Couldn't load summoner spells: \(String(describing: error))")
        }

        return nil
    }
}
