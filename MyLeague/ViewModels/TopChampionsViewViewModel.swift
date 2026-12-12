//
//  TopChampionsViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/23/24.
//

import Foundation
import Observation
import os
@Observable
class TopChampionsViewViewModel {
    private let account: AccountDto
    let championModel: ChampionModel
    
    var topChampionMasteries = [ChampionMasteryDto]()
    var isLoading = false
    init(account: AccountDto, championModel: ChampionModel) {
        self.account = account
        self.championModel = championModel
    }
    
    func fetch() async throws {
        isLoading = true
        do {
            let masteries = try await getChampionMasteried()
           
            self.topChampionMasteries = masteries
               
               
            
         
        } catch {
             Logger.data.error("Couldn't load top champions: \(String(describing: error))")
        }
        self.isLoading = false
    }
    
    func getTopChampion() async -> Champion? {
         guard let topChampionMastery = topChampionMasteries.first else {
             return nil
         }
         
         return await championModel.getChampionFromId(
             id: String(topChampionMastery.championId)
         )
     }
    
   
    func getChampionMasteried() async throws -> [ChampionMasteryDto] {
        try await Riot.api.championMasteries(puuid: account.puuid)
    }
}
