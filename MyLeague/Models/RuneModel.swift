//
//  RuneModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/28/24.
//

import Foundation
import SwiftUI
struct RuneReforged: Codable {
    let id: Int
    let key: String
    let icon: String
    let name: String
    let slots: [Slot]
}

struct Slot: Codable {
    let runes: [Rune]
}

struct Rune: Codable {
    let id: Int
    let key: String
    let icon: String
    let name: String
    let shortDesc: String
    let longDesc: String
}


final class RuneModel {
    private let versionManager: VersionManager
    /// Every rune by its ID, across all trees and slots.
    private let cache: DataDragonCache<[Int: Rune]>

    init(versionManager: VersionManager, dataDragonService: DataDragonService = .shared) {
        self.versionManager = versionManager
        self.cache = DataDragonCache { version, locale in
            let runes = try await dataDragonService.getRunes(version: version, locale: locale)
            return Dictionary(
                uniqueKeysWithValues: runes.flatMap { runeReforged in
                    runeReforged.slots.flatMap { slot in
                        slot.runes.map { rune in (rune.id, rune) }
                    }
                }
            )
        }
    }

    func getRuneFromId(id: Int) async throws -> Rune {
        let version = await versionManager.version
        let runeById = try await cache.value(version: version, locale: DataDragonLocale.current)
        guard let rune = runeById[id] else {
            throw MLError.decodeError
        }
        return rune
    }
}
