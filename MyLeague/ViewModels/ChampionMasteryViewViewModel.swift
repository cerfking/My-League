//
//  ChampionMasteryViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/19/24.
//

import Foundation
import Observation
import os

@Observable
class ChampionMasteryViewViewModel {
    private let puuid: String
    private let championId: String
    var isLoading = false
    var errorMessage: String?
    var championMastery: ChampionMasteryDto?
    init(puuid: String, championId: String) {
        self.puuid = puuid
        self.championId = championId
       
    }
    
    @MainActor
    func loadChampionMastery() async {
        guard championMastery == nil else { return }

        isLoading = true
        errorMessage = nil

        do {
            let mastery: ChampionMasteryDto = try await Riot.api.championMastery(
                puuid: puuid,
                championID: Int(championId) ?? 0
            )
            championMastery = mastery
        } catch {
            errorMessage = "Failed to load champion mastery"
            Logger.data.error("Couldn't load champion mastery: \(String(describing: error))")
        }

        isLoading = false
    }
}
