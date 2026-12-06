//
//  ChampionMasteryCellViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/24/24.
//

import Foundation
import Observation
@Observable
class ChampionMasteryCellViewViewModel {
    private let championModel: ChampionModel
    let championMastery: ChampionMasteryDto
    var champion: Champion?
    init(championMastery: ChampionMasteryDto, championModel: ChampionModel) {
        self.championMastery = championMastery
        self.championModel = championModel
    }
    func getChampion() async {
        self.champion = await championModel.getChampionFromId(
                  id: String(championMastery.championId)
              )
       
    }
}
