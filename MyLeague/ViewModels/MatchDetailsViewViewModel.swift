//
//  MatchDetailsViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/9/24.
//

import Foundation
import Observation
@Observable
class MatchDetailsViewViewModel {
    
    let championModel: ChampionModel
    
    var myTeamParticipants: [ParticipantDto] = []
    var opponentParticipants: [ParticipantDto] = []
    let participant: ParticipantDto
    let puuid: String
    let match: MatchDto
    let runeModel: RuneModel
    let summonerModel: SummonerModel

    init( puuid: String, match: MatchDto, championModel: ChampionModel, runeModel: RuneModel, summonerModel: SummonerModel) {
       
        self.puuid = puuid
        self.match = match
        self.championModel = championModel
        self.runeModel = runeModel
        self.summonerModel = summonerModel
        self.participant = match.info.participants.first(where: { $0.puuid == puuid })!
        self.myTeamParticipants = match.info.participants.filter({$0.teamId == participant.teamId && $0.puuid != puuid})
        self.opponentParticipants = match.info.participants.filter({$0.teamId != participant.teamId})
    }
    
    func getChampion() async -> Champion? {
          await championModel.getChampionFromId(
              id: String(participant.championId)
          )
    }
    
    func getTeamKills() -> Int {
        return participant.kills + myTeamParticipants.reduce(0) { $0 + $1.kills}
    }
    
    func getTeamDeaths() -> Int {
        return participant.deaths + myTeamParticipants.reduce(0) { $0 + $1.deaths}
    }
    
    func getTeamAssits() -> Int {
        return participant.assists + myTeamParticipants.reduce(0) { $0 + $1.assists}
    }
    
    func getTeamKDA() -> String {
        return "\(getTeamKills())/\(getTeamDeaths())/\(getTeamAssits())"
    }
    
    func getOpponentKills() -> Int {
        return opponentParticipants.reduce(0) { $0 + $1.kills}
    }
    
    func getOpponentDeaths() -> Int {
        return opponentParticipants.reduce(0) { $0 + $1.deaths}
    }
    
    func getOpponentAssits() -> Int {
        return opponentParticipants.reduce(0) { $0 + $1.assists}
    }
    
    func getOpponentKDA() -> String {
        return "\(getOpponentKills())/\(getOpponentDeaths())/\(getOpponentAssits())"
    }
}
