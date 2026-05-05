//
//  ChampionMasteryView.swift
//  MyLeague
//
//  Created by Sebastian on 5/18/24.
//

import SwiftUI
import Kingfisher

struct ChampionMasteryView: View {
    let viewModel: ChampionMasteryViewViewModel
    
    var body: some View {
        VStack {
            HStack {
                Text("ChampionAchievement-String")
                    .font(.title2)
                    .bold()
                Spacer()
            }
            HStack {
                if let championMastery = viewModel.championMastery {
                    if championMastery.championLevel == 1 {
                        KFImage(URL(string: "https://wiki.leagueoflegends.com/en-us/images/Champion_Mastery_Level_1_Flair_old.png"))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                    } else if championMastery.championLevel >= 7 {
                        KFImage(URL(string: "https://wiki.leagueoflegends.com/en-us/images/Champion_Mastery_Level_7_Flair_old.png"))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                    } else {
                        KFImage(URL(string: "https://wiki.leagueoflegends.com/en-us/images/Champion_Mastery_Level_\(championMastery.championLevel)_Flair_old.png"))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                    }
                    
                }
                Spacer()
                VStack {
                    if let championMastery = viewModel.championMastery {
                        Text("\(championMastery.championLevel)")
                            .bold()
                    }
                  
                    Text("CurrentLevel-String")
                        .foregroundColor(.secondary)
                        .font(.footnote)
                }
                Spacer()
                VStack {
                    if let championMastery = viewModel.championMastery {
                        if championMastery.championLevel < 7 {
                            Text("\(championMastery.championPoints)/\(championMastery.championPoints + Int( championMastery.championPointsUntilNextLevel))")
                                .bold()
                        } else {
                            Text("\(championMastery.championPoints)")
                                .bold()
                        }
                        
                      
                    }
                    Text("AchievementPoints-String")
                        .foregroundColor(.secondary)
                        .font(.footnote)
                }
            }
           
          
            
            
        }
        .padding()
        .task {
            await viewModel.loadChampionMastery()
        }
    }
}

#Preview {
    ChampionMasteryView(viewModel: ChampionMasteryViewViewModel(puuid: "ufLHHGThkFK-xlzwVZpB_N-fvhX_Od03iR79BH-cYal6TqQozshOKXGJ2o15dcFTsfmSO_PD2MAHCg", championId: "103"))
}
