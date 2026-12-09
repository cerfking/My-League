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
    
    /// One stat on the match chart.
    struct ChartStat {
        let name: LocalizedStringResource
        /// The player's own value, formatted for display.
        let value: String
        /// The player's value against the team's best: 1 means the best on the team.
        let individual: Float
        /// The team's average against the team's best.
        let teamAverage: Float
    }

    /// The stats on the match chart, clockwise from the top.
    var chartStats: [ChartStat] {
        let team = match.info.participants.filter { $0.teamId == participant.teamId }
        let teamKills = team.reduce(0) { $0 + $1.kills }

        func stat(_ name: LocalizedStringResource, _ measure: (ParticipantDto) -> Double, format: (Double) -> String) -> ChartStat {
            let values = team.map(measure)
            let best = values.max() ?? 0
            let average = values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
            let own = measure(participant)
            return ChartStat(
                name: name,
                value: format(own),
                individual: best > 0 ? Float(own / best) : 0,
                teamAverage: best > 0 ? Float(average / best) : 0
            )
        }
        let whole: (Double) -> String = { Int($0).formatted() }

        return [
            stat("KillParticipation-String", { teamKills > 0 ? Double($0.kills + $0.assists) / Double(teamKills) : 0 },
                 format: { $0.formatted(.percent.precision(.fractionLength(1))) }),
            stat("Income-String", { Double($0.goldEarned) }, format: whole),
            stat("KDA", { Double($0.kills + $0.assists) / Double(max($0.deaths, 1)) },
                 format: { $0.formatted(.number.precision(.fractionLength(1))) }),
            stat("DamageTaken-String", { Double($0.totalDamageTaken) }, format: whole),
            stat("Damage-String", { Double($0.totalDamageDealtToChampions) }, format: whole),
            stat("Heal-String", { Double($0.totalHeal) }, format: whole),
        ]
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
