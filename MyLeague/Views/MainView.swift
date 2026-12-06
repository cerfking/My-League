//
//  MainView.swift
//  MyLeague
//
//  Created by Sebastian on 5/23/24.
//

import SwiftUI

struct MainView: View {
    @EnvironmentObject var versionManager: VersionManager
    @Binding var isMainViewPresented: Bool
    let account: AccountDto
    @State private var championModel: ChampionModel?
    @State private var summonerModel: SummonerModel?
    @State private var matchHistoryViewModel: MatchHistoryViewViewModel?
    @State private var topChampionsViewModel: TopChampionsViewViewModel?
    init(isMainViewPresented: Binding<Bool>, account: AccountDto) {
        _isMainViewPresented = isMainViewPresented
        self.account = account
    }
    
    var body: some View {
        
        TabView {
            if let matchHistoryViewModel {
                            MatchHistoryView(
                                viewModel: matchHistoryViewModel,
                                isMainViewPresented: $isMainViewPresented
                            )
                            .tabItem {
                                Label("Match", systemImage: "gamecontroller.fill")
                            }
                        }
            if let topChampionsViewModel {
                          TopChampionsView(viewModel: topChampionsViewModel)
                              .tabItem {
                                  Label("Me", systemImage: "person.fill")
                              }
                      }
            
                
        }
        .task {
                   guard championModel == nil else { return }

                   let championModel = ChampionModel(versionManager: versionManager)
                   let summonerModel = SummonerModel(versionManager: versionManager)

                   self.championModel = championModel
                   self.summonerModel = summonerModel
                   self.matchHistoryViewModel = MatchHistoryViewViewModel(
                       account: account,
                       championModel: championModel,
                       summonerModel: summonerModel,
                       versionManager: versionManager
                   )
                   self.topChampionsViewModel = TopChampionsViewViewModel(
                       account: account,
                       championModel: championModel
                   )
               }
      
    }
}

#Preview {
    MainView(isMainViewPresented: .constant(true), account: AccountDto(puuid: "ufLHHGThkFK-xlzwVZpB_N-fvhX_Od03iR79BH-cYal6TqQozshOKXGJ2o15dcFTsfmSO_PD2MAHCg", gameName: "RunningCoconut", tagLine: "NA1"))
        .environmentObject(VersionManager())
}
