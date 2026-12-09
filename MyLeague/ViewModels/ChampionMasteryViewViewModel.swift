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
    private let apiClient: RiotAPIClient
    var isLoading = false
    var errorMessage: String?
    var championMastery: ChampionMasteryDto?
    init(puuid: String, championId: String, apiClient: RiotAPIClient = .shared) {
        self.puuid = puuid
        self.championId = championId
        self.apiClient = apiClient
       
    }
    
    @MainActor
    func loadChampionMastery() async {
        guard championMastery == nil else { return }

        isLoading = true
        errorMessage = nil

        do {
            championMastery = try await apiClient.getChampionMastery(
                puuid: puuid,
                championId: championId
            )
        } catch {
            errorMessage = "Failed to load champion mastery"
            Logger.data.error("Couldn't load champion mastery: \(String(describing: error))")
        }

        isLoading = false
    }
}
