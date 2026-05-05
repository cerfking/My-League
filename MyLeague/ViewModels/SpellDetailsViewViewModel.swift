//
//  SpellDetailsViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/13/24.
//

import Foundation
import Observation
@Observable
class SpellDetailsViewViewModel {
    private let champion: Champion
    var spell: ChampionSpell?
   // var spells: [ChampionSpell] = []
    var passive: ChampionPassive?
  //  var spellTag: String = "P"
    
    var videoURL: URL?
    private func calculateKey(championKey: String) -> String {
        var key: String = ""
        let intValule = Int(championKey) ?? 0
       
        if intValule < 10 {
            key = "000\(championKey)"
            
        } else if intValule < 100 {
            key = "00\(championKey)"
           
        } else if intValule < 1000 {
            key = "0\(championKey)"
           
        }
        return key
    }
    init(champion: Champion, spell: ChampionSpell) {
        self.champion = champion
        self.spell = spell
      //  self.videoURL = URL(string: "https://d28xe8vt774jo5.cloudfront.net/champion-abilities/\(calculateKey(championKey: champion.key))/ability_\(calculateKey(championKey: champion.key))_P1.webm")
        self.videoURL = URL(string: "https://d28xe8vt774jo5.cloudfront.net/champion-abilities/\(calculateKey(championKey: champion.key))/ability_\(calculateKey(championKey: champion.key))_\(spell.id.last ?? "Q")1.webm")
        
    }
    init(champion: Champion, passive: ChampionPassive) {
        self.champion = champion
        self.passive = passive
        self.videoURL = URL(string: "https://d28xe8vt774jo5.cloudfront.net/champion-abilities/\(calculateKey(championKey: champion.key))/ability_\(calculateKey(championKey: champion.key))_P1.webm")
    }
}
