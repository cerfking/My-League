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


class RuneModel {
   
    private let dataDragonService: DataDragonService

    private let versionManager: VersionManager
    
    private var cachedRunes: [RuneReforged]?
    
    private var cachedVersion: String?
    
    private var cachedLocale: String?
    
    private var cachedRuneById: [Int: Rune] = [:]
    
    private var currentLocale: String {
        let languageCode = Locale.current.language.languageCode?.identifier
        return languageCode == "zh" ? "zh_CN" : "en_US"

       
    }


    
    

    
    init(versionManager: VersionManager,dataDragonService: DataDragonService = .shared) {
        self.versionManager = versionManager
        self.dataDragonService = dataDragonService
    }
    
    private func loadRunesIfNeeded(locale: String) async throws -> [RuneReforged] {
        let version = await MainActor.run {
            versionManager.version
        }

        if let cachedRunes,
           cachedVersion == version,
           cachedLocale == locale {
            return cachedRunes
        }

        let runes = try await dataDragonService.getRunes(
            version: version,
            locale: locale
        )

        self.cachedRunes = runes
        self.cachedVersion = version
        self.cachedLocale = locale
        
        let runeById = Dictionary(
            uniqueKeysWithValues: runes.flatMap { runeReforged in
                runeReforged.slots.flatMap { slot in
                    slot.runes.map { rune in
                        (rune.id, rune)
                    }
                }
            }
        )

        self.cachedRuneById = runeById


        return runes
    }


    func getRuneFromId(id: Int) async throws -> Rune {
       
        _ = try await loadRunesIfNeeded(locale: currentLocale)

          if let rune = cachedRuneById[id] {
              return rune
          }

          throw MLError.decodeError
    
    }
}
