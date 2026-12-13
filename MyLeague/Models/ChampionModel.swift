//
//  ChampionModel.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/20.
//

import Foundation
import os
struct ChampionData: Codable {
    let data: [String: Champion]
}

struct Champion: Codable, Identifiable {
    let id: String
    let key: String
    let name: String
    let title: String
    let image: ChampionImage
    let skins: [ChampionSkin]
    let lore: String
    let blurb: String
    let allytips: [String]
    let enemytips: [String]
    let tags: [String]
    let partype: String
    let info: ChampionInfo
    let stats: ChampionStats
    let spells: [ChampionSpell]
    let passive: ChampionPassive
}
struct ChampionSkin: Codable, Identifiable {
    let id: String
    let num: Int
    let name: String
    let chromas: Bool
    let parentSkin: Int?
}
struct ChampionInfo: Codable {
    let attack: Int
    let defense: Int
    let magic:  Int
    let difficulty: Int
}
struct ChampionSpell: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let cooldownBurn: String
    let costBurn: String
    let image: ChampionImage
    let rangeBurn: String
}
struct ChampionPassive: Codable {
    let name: String
    let description: String
    let image: ChampionImage
}


struct ChampionImage: Codable {
    let full: String
    let sprite: String
    let group: String
    let x: Int
    let y: Int
    let w: Int
    let h: Int
}

struct ChampionStats: Codable {
    let hp: Int
    let hpperlevel: Int
    let mp: Int
    let mpperlevel: Double
    let movespeed: Int
    let armor: Double
    let armorperlevel: Double
    let spellblock: Double
    let spellblockperlevel: Double
    let attackrange: Int
    let attackdamage: Int
    let attackdamageperlevel:  Double
    let attackspeedperlevel: Double
    let attackspeed: Double
    
}

final class ChampionModel {
    private let versionManager: VersionManager
    private let cache: DataDragonCache<ChampionData>

    init(versionManager: VersionManager, dataDragonService: DataDragonService = .shared) {
        self.versionManager = versionManager
        self.cache = DataDragonCache { version, locale in
            try await dataDragonService.getChampionFull(version: version, locale: locale)
        }
    }

    func getChampionFromId(id: String) async -> Champion? {
        do {
            let version = await versionManager.version
            let championData = try await cache.value(version: version, locale: DataDragonLocale.current)
            return championData.data.values.first { $0.key == id }
        } catch {
            Logger.data.error("Couldn't load champions: \(String(describing: error))")
            return nil
        }
    }
}
