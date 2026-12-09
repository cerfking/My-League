//
//  MainViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/9.
//

import Foundation
import Observation
import WidgetKit
import os
@Observable
class MatchHistoryViewViewModel {
    
    let championModel: ChampionModel
    let summonerModel: SummonerModel
  //  private var puuid: String
    private let apiClient: RiotAPIClient
    private let versionManager: VersionManager

    let account: AccountDto
    var summoner: SummonerDTO?
    var champions: [Champion] = []
    var matchIds: [String] = []
    var matches: [MatchDto] = []
    var hasLoaded = false

    
//    init(puuid: String) {
//        self.puuid = puuid
//
//        
//    }
    init(account: AccountDto, championModel: ChampionModel, summonerModel: SummonerModel, versionManager: VersionManager, apiClient: RiotAPIClient = .shared) {
        self.account = account
        self.championModel = championModel
        self.summonerModel = summonerModel
        self.apiClient = apiClient
        self.versionManager = versionManager
    }
    
    func loadDataIfNeeded() async {
        guard !hasLoaded else {
           
            return
        }

        hasLoaded = true
        await loadData()
    }

    func loadData() async {
        await loadSummoner()
        await loadTopChampions(count: 3)
        await loadMatchIds()
        await loadMatches()
        WidgetCenter.shared.reloadAllTimelines()
        
    }
    func loadSummoner() async {
          do {
              self.summoner = try await getSummoner()
              if let summoner = summoner {
                  let version = await MainActor.run {
                      versionManager.version
                  }
                  let summonerProfileIconURL = "https://ddragon.leagueoflegends.com/cdn/\(version)/img/profileicon/\(summoner.profileIconId).png"
                  let summonerLevel = String(summoner.summonerLevel)
                 
                  AppGroupStorage.shared.summonerProfileIconURL = summonerProfileIconURL
                 
                  AppGroupStorage.shared.summonerLevel = summonerLevel
                 
              }
              
          } catch {
              Logger.data.error("Couldn't load the summoner: \(String(describing: error))")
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
               
                if let topChampion = champions.first {
                    let topChampionImageURL = "https://ddragon.leagueoflegends.com/cdn/img/champion/splash/\(topChampion.id)_0.jpg"
                    AppGroupStorage.shared.topChampionImageURL = topChampionImageURL
                  
                }
            } catch {
                Logger.data.error("Couldn't load top champions: \(String(describing: error))")
            }
    }

    func loadMatchIds() async {
            do {
                self.matchIds = try await getMatches()
            } catch {
                Logger.data.error("Couldn't load match IDs: \(String(describing: error))")
            }
    }

    func loadMatches() async {
            matches = []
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

struct SummonerDTO: Codable {
    let accountId: String?
    let profileIconId: Int
    let revisionDate: UInt64
    //let name: String
    let id: String?
    let puuid: String
    let summonerLevel: UInt64
}
