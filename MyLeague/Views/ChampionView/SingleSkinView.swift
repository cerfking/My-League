//
//  SingleSkinView.swift
//  MyLeague
//
//  Created by Sebastian on 5/22/24.
//



import SwiftUI
import Kingfisher

struct SingleSkinView: View {
    @EnvironmentObject var versionManager: VersionManager
    private let champion: Champion
    private let num: Int
    init(champion: Champion, num: Int) {
        self.champion = champion
        self.num = num
    }
    var body: some View {
        
        
        KFImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/img/champion/loading/\(champion.id)_\(num).jpg"))
        
            .resizable()
          
            .scaledToFit()
         
           // .aspectRatio(contentMode: .fit)
           
       

    }
}

