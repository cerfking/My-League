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
/// The signed-in player's page: profile, most-played champions and recent
/// games. On the main actor, because the view reads all of it.
@MainActor
@Observable
class MatchHistoryViewViewModel {
    let championModel: ChampionModel
    let summonerModel: SummonerModel
    private let versionManager: VersionManager

    let account: AccountDto
    var summoner: SummonerDTO?
    var champions: [Champion] = []
    var matchIds: [String] = []
    var matches: [MatchDto] = []
    var hasLoaded = false

    init(account: AccountDto, championModel: ChampionModel, summonerModel: SummonerModel, versionManager: VersionManager) {
        self.account = account
        self.championModel = championModel
        self.summonerModel = summonerModel
        self.versionManager = versionManager
    }

    func loadDataIfNeeded() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        await loadData()
    }

    /// The profile, top champions and games don't depend on each other,
    /// so they load at the same time.
    func loadData() async {
        async let profile: Void = loadSummoner()
        async let topChampions: Void = loadTopChampions(count: 3)
        async let games: Void = loadMatches()
        _ = await (profile, topChampions, games)
        WidgetCenter.shared.reloadAllTimelines()
    }

    func loadSummoner() async {
        do {
            let summoner: SummonerDTO = try await Riot.api.summoner(puuid: account.puuid)
            self.summoner = summoner
            // For the iPhone widget.
            AppGroupStorage.shared.summonerProfileIconURL =
                "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/profileicon/\(summoner.profileIconId).png"
            AppGroupStorage.shared.summonerLevel = String(summoner.summonerLevel)
        } catch {
            Logger.data.error("Couldn't load the summoner: \(String(describing: error))")
        }
    }

    func loadTopChampions(count: Int) async {
        do {
            let masteries: [ChampionMasteryDto] = try await Riot.api.championMasteries(puuid: account.puuid, top: count)
            var champions: [Champion] = []
            for mastery in masteries {
                if let champion = await championModel.getChampionFromId(id: String(mastery.championId)) {
                    champions.append(champion)
                }
            }
            self.champions = champions
            if let topChampion = champions.first {
                // For the iPhone widget.
                AppGroupStorage.shared.topChampionImageURL =
                    "https://ddragon.leagueoflegends.com/cdn/img/champion/splash/\(topChampion.id)_0.jpg"
            }
        } catch {
            Logger.data.error("Couldn't load top champions: \(String(describing: error))")
        }
    }

    /// One request for the list of IDs; games already on disk don't
    /// download again.
    func loadMatches() async {
        do {
            let ids = try await Riot.api.matchIDs(puuid: account.puuid, count: Riot.recentMatchCount)
            matchIds = ids
            let loaded = try await Riot.matches.matches(ids, as: MatchDto.self)
            // Swarm games ("STRAWBERRY") aren't shown.
            matches = loaded.filter { $0.info.gameMode != "STRAWBERRY" }
        } catch {
            Logger.data.error("Couldn't load matches: \(String(describing: error))")
        }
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
