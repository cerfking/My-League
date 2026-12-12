//
//  ProfileViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/4/26.
//

import Foundation

import Observation
import os
/// Another player's page, opened from a match: their profile, most-played
/// champions and recent games. On the main actor, because the view reads
/// all of it.
@MainActor
@Observable
class ProfileViewViewModel {
    let championModel: ChampionModel
    let summonerModel: SummonerModel
    private let versionManager: VersionManager

    let account: AccountDto
    var summoner: SummonerDTO?
    var champions: [Champion] = []
    var matchIds: [String] = []
    var matches: [MatchDto] = []

    init(account: AccountDto, championModel: ChampionModel, summonerModel: SummonerModel, versionManager: VersionManager) {
        self.account = account
        self.championModel = championModel
        self.summonerModel = summonerModel
        self.versionManager = versionManager
    }

    /// The profile, top champions and games don't depend on each other,
    /// so they load at the same time.
    func loadData(completion: @escaping (Bool) -> Void) async {
        async let profile: Void = loadSummoner()
        async let topChampions: Void = loadTopChampions(count: 3)
        async let games: Void = loadMatches()
        _ = await (profile, topChampions, games)
        completion(true)
    }

    func loadSummoner() async {
        do {
            let summoner: SummonerDTO = try await Riot.api.summoner(puuid: account.puuid)
            self.summoner = summoner
        } catch {
            Logger.data.error("Couldn't load the summoner for \(self.account.gameName)#\(self.account.tagLine): \(String(describing: error))")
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
        } catch {
            Logger.data.error("Couldn't load top champions: \(String(describing: error))")
        }
    }

    /// One request for the list of IDs; games already on disk (shared with
    /// your own history, say) don't download again.
    func loadMatches() async {
        do {
            let ids = try await Riot.api.matchIDs(puuid: account.puuid, count: Riot.recentMatchCount)
            matchIds = ids
            let loaded = try await Riot.matches.matches(ids, as: MatchDto.self)
            // Swarm games ("STRAWBERRY") aren't shown.
            matches = loaded.filter { $0.info.gameMode != "STRAWBERRY" }
        } catch {
            Logger.data.error("Couldn't load matches for \(self.account.gameName)#\(self.account.tagLine): \(String(describing: error))")
        }
    }
}
