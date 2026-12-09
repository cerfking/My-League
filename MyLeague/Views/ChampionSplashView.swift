//
//  SplashView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/28.
//

import SwiftUI
struct ChampionSplashView: View {
    private var championId: String = ""
    init(championId: String) {
        self.championId = championId
    }
    var body: some View {
        
        RemoteImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/img/champion/splash/\(championId)_0.jpg"))
            .resizable()
            .scaledToFit()

          
        
    }
}

#Preview {
    ChampionSplashView(championId: "Ahri")
}
