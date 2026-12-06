//
//  ChampionMasteryView.swift
//  MyLeague
//
//  Created by Sebastian on 5/23/24.
//

import SwiftUI

struct TopChampionsView: View {
    @EnvironmentObject var versionManager: VersionManager
    @State var viewModel: TopChampionsViewViewModel
    @State private var topChampion: Champion?
    init(viewModel: TopChampionsViewViewModel) {
        self.viewModel = viewModel
        
    }
    var body: some View {
        NavigationStack {
            ZStack {
               
               
              //  ScrollView {
                    List {
                        if let topChampion {
                            ChampionSplashView(championId: topChampion.id)
                                .mask(LinearGradient(gradient: Gradient(stops: [
                                                                   .init(color: .black, location: 0),
                                                                   
                                                                   .init(color: .clear, location: 1)
                                                                 
                                                               ]), startPoint: .top, endPoint: .bottom))
                                .listRowInsets(EdgeInsets())
                                .listRowSeparator(.hidden)
                        }
                           
                        ForEach(viewModel.topChampionMasteries) { topChampionMastery in
                            ChampionMasteryCellView(viewModel: ChampionMasteryCellViewViewModel(championMastery: topChampionMastery, championModel: viewModel.championModel))
                                .frame(height: 80)
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color(uiColor: .secondarySystemBackground))
                        }
                        
                    }
                    .listStyle(.plain)
                    
                    
               // }
                if viewModel.isLoading {
                    ProgressView()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle("Champions")
        }
      
       
       
        
            .task {
                if viewModel.topChampionMasteries.isEmpty {
                    try? await viewModel.fetch()
                }
                
                topChampion = await viewModel.getTopChampion()
                
               // try? await viewModel.fetch()
            }
        
        
           
        
           
          
    }
}

#Preview {
    let versionManager = VersionManager()
    let championModel = ChampionModel(versionManager: versionManager)
    TopChampionsView(viewModel: TopChampionsViewViewModel(account: AccountDto(puuid: "ufLHHGThkFK-xlzwVZpB_N-fvhX_Od03iR79BH-cYal6TqQozshOKXGJ2o15dcFTsfmSO_PD2MAHCg", gameName: "RunningCoconut", tagLine: "NA1"), championModel: championModel))
        .environmentObject(VersionManager())
}
