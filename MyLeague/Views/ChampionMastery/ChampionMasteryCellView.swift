//
//  ChampionMasteryCellView.swift
//  MyLeague
//
//  Created by Sebastian on 5/24/24.
//

import SwiftUI

struct ChampionMasteryCellView: View {
    @EnvironmentObject var versionManager: VersionManager
    @State var viewModel: ChampionMasteryCellViewViewModel
    var body: some View {
        Group {
            if let champion = viewModel.champion {
                GeometryReader { proxy in
                    let size = proxy.size
                    
                        HStack {
                            ChampionSquareView(champion: champion)
                                .frame(width: size.height * 0.6, height: size.height * 0.6)
                            VStack(alignment: .leading) {
                                Text(champion.name)
                                    .bold()
                                Text(champion.title)
                                    .font(.footnote)
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                            }
                            .padding(.leading,3)
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("\(viewModel.championMastery.championPoints) / Level \(viewModel.championMastery.championLevel)")
                                    .font(.footnote)
                                Text("Last Play: \(DateConvertor.shared.convert(timestamp: viewModel.championMastery.lastPlayTime))")
                                    .font(.footnote)
                            }
                            
                            
                        }
                       
                    
                   
                    .padding()
                }
                
                
                
            } else {
                ProgressView()
            }
            
        }
        .task {
            await viewModel.getChampion()
        }
        
            
        
    }
    
}

#Preview {
    let versionManager = VersionManager()
    let championModel = ChampionModel(versionManager: versionManager)
    ChampionMasteryCellView(viewModel: ChampionMasteryCellViewViewModel(championMastery: ChampionMasteryDto(puuid: "ufLHHGThkFK-xlzwVZpB_N-fvhX_Od03iR79BH-cYal6TqQozshOKXGJ2o15dcFTsfmSO_PD2MAHCg", championPointsUntilNextLevel: 3405, chestGranted: false, championId: 412, lastPlayTime: 1714814741000, championLevel: 8, summonerId: nil, championPoints: 61195, championPointsSinceLastLevel: 7595, tokensEarned: 3), championModel: championModel))
        .environmentObject(VersionManager())
        .frame(height: 100)
}
