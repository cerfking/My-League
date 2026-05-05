//
//  MatchCardViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/22.
//

import Foundation
import Observation
@Observable
class MatchCardViewViewModel {
    let puuid: String
    let match: MatchDto
    let participant: ParticipantDto
    var champion: Champion?
    var rune: Rune?
    var summoner1: Summoner?
    var summoner2: Summoner?
    private let championModel: ChampionModel
    private let summonerModel: SummonerModel
    
    init?(puuid: String, match: MatchDto, championModel: ChampionModel, summonerModel: SummonerModel) {
        guard let participant = match.info.participants.first(where: { $0.puuid == puuid }) else {
            return nil
        }

        self.puuid = puuid
        self.match = match
        self.participant = participant
        self.championModel = championModel
        self.summonerModel = summonerModel
    }
    func loadChampion() async {
          champion = await championModel.getChampionFromId(
              id: String(participant.championId)
          )
      }

    func loadSummonerSpells() async {
        let summoner1 = await summonerModel.getSummonerFromKey(key: String(participant.summoner1Id))
        let summoner2 = await summonerModel.getSummonerFromKey(key: String(participant.summoner2Id))

        await MainActor.run {
            self.summoner1 = summoner1
            self.summoner2 = summoner2
        }
    }
}
