//
//  ChampionSkinsViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/22/24.
//

import Foundation
import Observation
@Observable
class ChampionSkinsViewViewModel {
    let champion: Champion
    init(champion: Champion) {
        self.champion = champion
    }
}
