//
//  MainView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/5.
//

import SwiftUI
struct MatchHistoryView: View {
    @EnvironmentObject var versionManager: VersionManager
    @Environment(SessionTimer.self) private var sessionTimer
    var viewModel: MatchHistoryViewViewModel
    @Binding var isMainViewPresented: Bool
    @State var isLoading: Bool = false
    @State private var isShowingSessionTimer = false
    init(viewModel: MatchHistoryViewViewModel, isMainViewPresented: Binding<Bool>) {
        self.viewModel = viewModel
        _isMainViewPresented = isMainViewPresented
        
    }
//
    var body: some View {
        NavigationStack {
            ZStack {
                if !isLoading {
                    ScrollView {
                        VStack {
                            if let summoner = viewModel.summoner {
                                ZStack {
                                  //  srsnowdownbackground
                                    Image("Mageseeker_CB")
                                        .resizable()
                                        .scaledToFit()
                                       
                                    VStack {
                                       // KFImage
                                        ZStack(alignment: .bottom) {
                                            RemoteImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/profileicon/\(summoner.profileIconId).png"))
                                                .resizable()
                                                .scaledToFit()
                                                .aspectRatio(contentMode: .fit)
                                                .clipShape(/*@START_MENU_TOKEN@*/Circle()/*@END_MENU_TOKEN@*/)
                                                .frame(width: 80, height: 80)
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 10)
                                                    .frame(width:30, height:20)
                                                    .foregroundColor(Color(red: 36/255, green: 36/255, blue: 36/255))
                                                Text("\(summoner.summonerLevel)")
                                                    .foregroundStyle(.white)
                                                    .bold()
                                                    .font(.footnote)
                                            }
                                            .offset(y: 8)
                                           
                                        }
                                        .padding(.bottom)
                                        
                                           
                                        HStack {
                                            Text(viewModel.account.gameName)
                                                .foregroundStyle(.white)
                                                .bold()
                                                .font(.title2)
                                            Text("#\(viewModel.account.tagLine)")
                                                .bold()
                                                .font(.title2)
                                                .foregroundColor(.gray)
                                        }
                                          
                                    }
                                }
                                
                                    
                                HStack {
                                    Text("MostPlayed-String")
                                        .font(.footnote)
                                        .bold()
                                    Spacer()
                                }
                                .containerRelativeFrame(.horizontal) { width, _ in width * 0.84 } // 8% in from each side
                                
                                //Text("MostPlayed-String")
                                   // .offset(x:-125)
                    
                                HStack {
                                    ForEach(viewModel.champions, id: \.id) { champion in
                                        
                                        
                                        NavigationLink(destination: ChampionView(viewModel: ChampionViewViewModel(champion: champion))) {
                                            ChampionSquareView(champion: champion)
                                                .aspectRatio(1, contentMode: .fit)
                                                .containerRelativeFrame(.horizontal) { width, _ in width * 0.18 }
                                                .padding(.horizontal)
                                               
                                                
                                        }
                                
                                               
                                        
                                        
                                    }
                                        
                                }
                               // ScrollView(.horizontal) {
                                   // LazyHStack(spacing: 0) {
                                VStack {
                                    ForEach(viewModel.matches, id: \.info.gameId) { match in
                                        
                                       // MatchCardView(puuid: puuid, match: match)
                                        NavigationLink {
                                             let detailsVM = MatchDetailsViewViewModel(
                                                 puuid: viewModel.account.puuid,
                                                 match: match,
                                                 championModel: viewModel.championModel,
                                                 runeModel: RuneModel(versionManager: versionManager),
                                                 summonerModel: viewModel.summonerModel
                                             )
                                                 MatchDetailsView(viewModel: detailsVM)
                                             
                                        } label: {
                                            if let cardVM = MatchCardViewViewModel(
                                                puuid: viewModel.account.puuid,
                                                match: match,
                                                championModel: viewModel.championModel,
                                                summonerModel: viewModel.summonerModel
                                            ) {
                                                MatchCardView(viewModel: cardVM)
                                                    .containerRelativeFrame(.horizontal) { width, _ in width * 0.9 }
                                                    .padding(.top)
                                            }
                                          
                                             
                                        }
                                        
                                        .buttonStyle(PlainButtonStyle())
                                        
                                           
                                    }
                                }
                                        
                                   // }
                                    
                                   
                                    
                                   
                                    .scrollTargetLayout()
                             //   }
                               
                              //  .scrollTargetBehavior(.viewAligned)
                               // .scrollIndicators(.hidden)
                                
                                

                            }
                            
        //                    Button("Switch Account") {
        //
        //                        isMainViewPresented = false
        //                    }
                         

                        }
                    }
                    .scrollIndicators(.hidden)
                }
                
                else {
                    RoundedRectangle(cornerRadius: 10)
                        .frame(width:120, height:120)
                        .foregroundColor(Color(uiColor: .secondarySystemBackground).opacity(0.7))
                    ProgressView("Loading")
                }
                
            }
            
            
            .navigationTitle("MatchHistory-String")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: {
                        isMainViewPresented = false
                    }, label: {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(Color(.label))
                    })
              
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingSessionTimer = true
                    } label: {
                        Image(systemName: sessionTimer.isRunning ? "timer.circle.fill" : "timer")
                            .foregroundColor(sessionTimer.isRunning ? .orange : Color(.label))
                    }
                    .accessibilityLabel("Play session")
                }
            }
            .sheet(isPresented: $isShowingSessionTimer) {
                SessionTimerSheet()
            }
            
        }
        .task {
            guard !viewModel.hasLoaded else {
                return
            }
            isLoading = true
            await viewModel.loadDataIfNeeded()
            isLoading = false
            
        }
        
        
        
        
       
    }
}

