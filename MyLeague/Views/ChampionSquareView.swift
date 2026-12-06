//
//  ChampionSquareView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/28.
//

import SwiftUI
import Kingfisher

struct ChampionSquareView: View {
    @EnvironmentObject var versionManager: VersionManager
    private let champion: Champion
    init(champion: Champion) {
        self.champion = champion
    }
    var body: some View {
        
        
        KFImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/champion/\(champion.image.full)"))
        
            .resizable()
            .scaleEffect(1.1)
            .scaledToFit()
         
           // .aspectRatio(contentMode: .fit)
            .clipShape(.circle)
           
       

    }
}

