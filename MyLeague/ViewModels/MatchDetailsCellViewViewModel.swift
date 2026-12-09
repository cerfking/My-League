//
//  MatchDetailsCellViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/12/24.
//

import Foundation
import Observation
import os
@Observable
class MatchDetailsCellViewViewModel {
    let championModel: ChampionModel
    private let runeModel: RuneModel
    let summonerModel: SummonerModel

   
    let participant: ParticipantDto
    let match: MatchDto
    var champion: Champion?
    var rune: Rune?
    var summoner1: Summoner?
    var summoner2: Summoner?
    var itemIDs: [Int] = []
 
    init(participant: ParticipantDto, match: MatchDto,  championModel: ChampionModel, runeModel: RuneModel, summonerModel: SummonerModel) {
     
        self.match = match
        self.participant = participant
        self.championModel = championModel
        self.itemIDs = [participant.item0, participant.item1, participant.item2, participant.item3, participant.item4, participant.item5]
        self.runeModel = runeModel
        self.summonerModel = summonerModel
       
        
    }
    
    func loadChampion() async {
         self.champion = await championModel.getChampionFromId(
             id: String(participant.championId)
         )
     }
    
    func getIndividualIncomeRatio() -> Float {
        let teamParticipants = match.info.participants.filter({$0.teamId == participant.teamId})
       
        guard let maxIncome = teamParticipants.map({ $0.goldEarned }).max() else { return 0.5 }
        return Float(participant.goldEarned) / Float(maxIncome)
    }
    
    func getTeamIncomeRatio() -> Float {
        let teamParticipants = match.info.participants.filter({$0.teamId == participant.teamId})
        let totalIncome = teamParticipants.reduce(0) { $0 + $1.goldEarned}
        
        let averageIncome = Float(totalIncome) / Float(teamParticipants.count)
       
        guard let maxIncome = teamParticipants.map({ $0.goldEarned }).max() else { return 0.5 }
      
        return averageIncome / Float(maxIncome)
    }
    
    
    func getIndividualDamageRatio() -> Float {
        let teamParticipants = match.info.participants.filter({$0.teamId == participant.teamId})
       
        guard let maxDamage = teamParticipants.map({ $0.totalDamageDealtToChampions }).max() else { return 0.5 }
        return Float(participant.totalDamageDealtToChampions) / Float(maxDamage)
    }
    
    func getTeamDamageRatio() -> Float {
        let teamParticipants = match.info.participants.filter({$0.teamId == participant.teamId})
        let totalDamage = teamParticipants.reduce(0) { $0 + $1.totalDamageDealtToChampions}
        let averageDamage = Float(totalDamage) / Float(teamParticipants.count)
       
        guard let maxDamage = teamParticipants.map({ $0.totalDamageDealtToChampions }).max() else { return 0.5 }
      
        return averageDamage / Float(maxDamage)
    }
    
    func getIndividualDamageTakenRatio() -> Float {
        let teamParticipants = match.info.participants.filter({$0.teamId == participant.teamId})
       
        guard let maxDamageTaken = teamParticipants.map({ $0.totalDamageTaken }).max() else { return 0.5 }
        return Float(participant.totalDamageTaken) / Float(maxDamageTaken)
    }
    
    func getTeamDamageTakenRatio() -> Float {
        let teamParticipants = match.info.participants.filter({$0.teamId == participant.teamId})
        let totalDamageTaken = teamParticipants.reduce(0) { $0 + $1.totalDamageTaken}
        let averageDamage = Float(totalDamageTaken) / Float(teamParticipants.count)
       
        guard let maxDamageTaken = teamParticipants.map({ $0.totalDamageTaken }).max() else { return 0.5 }
      
        return averageDamage / Float(maxDamageTaken)
    }
    
    func getIndividualHealRatio() -> Float {
        let teamParticipants = match.info.participants.filter({$0.teamId == participant.teamId})
        guard let maxHeal = teamParticipants.map({ $0.totalHeal }).max() else { return 0.5 }
        return Float(participant.totalHeal) / Float(maxHeal)
    }
    
    func getTeamHealRatio() -> Float {
        let teamParticipants = match.info.participants.filter({$0.teamId == participant.teamId})
        let totalHeal = teamParticipants.reduce(0) { $0 + $1.totalHeal}
        let averageHeal = Float(totalHeal) / Float(teamParticipants.count)
       
        guard let maxHeal = teamParticipants.map({ $0.totalHeal }).max() else { return 0.5 }
      
        return averageHeal / Float(maxHeal)
    }
    
    func loadRune() async {
        do {
            let rune = try await runeModel.getRuneFromId(id: self.participant.perks.styles[0].selections[0].perk)
            await MainActor.run {
                self.rune = rune
            }
            
      
           
           } catch {
            Logger.data.error("Couldn't load the rune: \(String(describing: error))")
           }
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
