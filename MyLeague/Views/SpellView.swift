//
//  SpellView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/28.
//

import SwiftUI
import Kingfisher

struct SpellView: View {
    @EnvironmentObject var versionManager: VersionManager
    private let spell: ChampionSpell
    init(spell: ChampionSpell) {
        self.spell = spell
    }
    var body: some View {
       // ZStack(alignment: .bottomTrailing) {
        KFImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/spell/\(spell.image.full)"))
                .resizable()
                .scaledToFit()
            
      
    }
}

#Preview {
    SpellView(spell: ChampionSpell(id: "AhriR", name: "Spirit Rush", description: "Ahri dashes forward and fires essence bolts, damaging nearby enemies. Spirit Rush can be cast up to three times before going on cooldown, and gains additional recasts when taking down enemy champions.", cooldownBurn: "130/105/80", costBurn: "100", image: ChampionImage(full: "AhriR.png", sprite: "spell0.png", group: "spell", x: 240, y: 96, w: 48, h: 48), rangeBurn: "450"))
        .environmentObject(VersionManager())
}
