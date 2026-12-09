//
//  ProfileViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/4/26.
//

import Foundation

import Observation
import os
@Observable
class ProfileViewViewModel {
    
    let championModel: ChampionModel
    let summonerModel: SummonerModel
  
    private let apiClient: RiotAPIClient
    private let versionManager: VersionManager

    let account: AccountDto
    var summoner: SummonerDTO?
    var champions: [Champion] = []
    var matchIds: [String] = []
    var matches: [MatchDto] = []
    
    init(account: AccountDto, championModel: ChampionModel, summonerModel: SummonerModel, versionManager: VersionManager, apiClient: RiotAPIClient = .shared) {
        self.account = account
        self.championModel = championModel
        self.summonerModel = summonerModel
        self.apiClient = apiClient
        self.versionManager = versionManager
    }
    func loadData(completion:@escaping (Bool) -> Void) async {
        await loadSummoner()
        await loadTopChampions(count: 3)
        await loadMatchIds()
        await loadMatches()
        completion(true)
    }
    func loadSummoner() async {
          do {
              self.summoner = try await getSummoner()
          } catch {
              Logger.data.error("Couldn't load the summoner for \(self.account.gameName)#\(self.account.tagLine): \(String(describing: error))")
          }
    }
    func loadTopChampions(count: Int) async {
            do {
                let championMasteries = try await getChampionMasteried(count: count)
                var champions: [Champion] = []

                for mastery in championMasteries {
                    if let champ = await championModel.getChampionFromId(id: String(mastery.championId)) {
                        champions.append(champ)
                    }
                }
                self.champions = champions
            } catch {
                Logger.data.error("Couldn't load top champions: \(String(describing: error))")
            }
    }

    func loadMatchIds() async {
            do {
                self.matchIds = try await getMatches()
            } catch {
                self.matchIds = []
                Logger.data.error("Couldn't load match IDs for \(self.account.gameName)#\(self.account.tagLine): \(String(describing: error))")
               
            }
    }
    
    func loadMatches() async {
        matches = []
        guard !matchIds.isEmpty else {
                return
            }
        for matchId in matchIds {
            if let match = try? await getMatch(matchId: matchId) {
                if match.info.gameMode != "STRAWBERRY" {
                    matches.append(match)
                }
            }
        }
    }
    func getSummoner() async throws -> SummonerDTO {
        try await apiClient.getSummoner(puuid: account.puuid)
    }
    
    func getMatches() async throws -> [String] {
        try await apiClient.getMatchIds(puuid: account.puuid)
    }
    func getMatch(matchId: String) async throws -> MatchDto {
        try await apiClient.getMatch(matchId: matchId)
    }
   
    
    func getChampionMasteried(count: Int) async throws -> [ChampionMasteryDto] {
        try await apiClient.getChampionMasteries(puuid: account.puuid, count: count)
    }

}
