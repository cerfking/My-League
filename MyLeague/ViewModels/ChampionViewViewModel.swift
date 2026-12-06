//
//  ChampionViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/28.
//

import Foundation
import Observation
@Observable
class ChampionViewViewModel {
    let champion: Champion
    //@State private var viewModel: ChampionViewViewModel
    
    var selectedSpell: ChampionSpell?
    var selectedPassive: ChampionPassive?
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
    init(champion: Champion) {
        self.champion = champion
       
    }
    
    func getAttackDamage(level: Int) -> Int {
        let rawAttackDamage = Double(champion.stats.attackdamage) + (champion.stats.attackdamageperlevel) * Double(level - 1)
        return Int(round(rawAttackDamage))
    }
    
    func getHP(level: Int) -> Int {
        return (champion.stats.hp) + (champion.stats.hpperlevel) * (level - 1)
    }
    
    func getAttackSpeed(level: Int) -> Double {
        let levelUp = level - 1
        let increasePercentage = Double(champion.stats.attackspeedperlevel) / 100.0
        let temp =  increasePercentage * Double(levelUp) * (0.72 * Double(levelUp)) * 0.7

        let rawAttackSpeed = champion.stats.attackspeed + temp
       // print((1 + champion.stats.attackspeedperlevel / 100))
        let roundedAttackSpeedString = String(format: "%.2f", rawAttackSpeed)
        return Double(roundedAttackSpeedString) ?? 0
    }
    
    func getMagic(level: Int) -> Int {
        let rawMagic = Double(champion.stats.mp) + (champion.stats.mpperlevel) * Double(level - 1)
        return Int(round(rawMagic))
    }
    
    func getArmor(level: Int) -> Double {
        let rawArmor = (champion.stats.armor) + (champion.stats.armorperlevel) * Double(level - 1)
        let roundedArmorString = String(format: "%.2f", rawArmor)
        return Double(roundedArmorString) ?? 0
    }
    
    func getSpellBlock(level: Int) -> Double {
        let rawSpellBlock = (champion.stats.spellblock) + (champion.stats.spellblockperlevel) * Double(level - 1)
        let roundedSpellBlock = String(format: "%.2f", rawSpellBlock)
        return Double(roundedSpellBlock) ?? 0
    }
    
    
    
}
