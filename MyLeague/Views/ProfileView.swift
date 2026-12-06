//
//  ProfileView.swift
//  MyLeague
//
//  Created by Sebastian on 5/4/26.
//

import SwiftUI
import Kingfisher
struct ProfileView: View {
    @EnvironmentObject var versionManager: VersionManager
   
    @State var viewModel: ProfileViewViewModel
    
    @State var isLoading: Bool = false
    init(viewModel: ProfileViewViewModel) {
        self.viewModel = viewModel
        
    }
//
    var body: some View {
            ZStack {
                if isLoading {
                    RoundedRectangle(cornerRadius: 10)
                        .frame(width:120, height:120)
                        .foregroundColor(Color(uiColor: .secondarySystemBackground).opacity(0.7))
                    ProgressView("Loading")
                    
                } else if let summoner = viewModel.summoner {
                    ScrollView {
                        VStack {
                            
                                ZStack {
                              
                                    Image("Mageseeker_CB")
                                        .resizable()
                                        .scaledToFit()
                                       
                                    VStack {
                                    
                                        ZStack(alignment: .bottom) {
                                            KFImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/profileicon/\(summoner.profileIconId).png"))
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
                                .padding(.leading,UIScreen.main.bounds.width * 0.08)
                                
                                HStack {
                                    ForEach(viewModel.champions, id: \.id) { champion in
                                        
                                        
                                        NavigationLink(destination: ChampionView(viewModel: ChampionViewViewModel(champion: champion))) {
                                            ChampionSquareView(champion: champion)
                                                .frame(width: UIScreen.main.bounds.width * 0.18, height:  UIScreen.main.bounds.width * 0.18)
                                                .padding(.horizontal)
                                               
                                                
                                        }
                                
                                               
                                        
                                        
                                    }
                                        
                                }
                               // ScrollView(.horizontal) {
                                   // LazyHStack(spacing: 0) {
                            if viewModel.matches.isEmpty {
                                Text("No recent matches available")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                                    .padding()

                            } else {
                                VStack {
                                    ForEach(viewModel.matches, id: \.info.gameId) { match in
                                        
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
                                                    .frame(width: UIScreen.main.bounds.width * 0.9)
                                                    .padding(.top)
                                                    .padding(.horizontal, UIScreen.main.bounds.width * 0.05)
                                            }
                                          
                                             
                                        }
                                        
                                        .buttonStyle(PlainButtonStyle())
                                        
                                           
                                    }
                                }
                            }
                                
                           
                   
                                

                            

                        }
                    }
                    .scrollIndicators(.hidden)
                }
                
                else {
                    ContentUnavailableView(
                            "Profile unavailable",
                            systemImage: "person.crop.circle.badge.exclamationmark",
                            description: Text("Unable to load this player's profile.")
                        )
                }
                
            }
            
            
            .navigationTitle(viewModel.account.gameName)
            .navigationBarTitleDisplayMode(.inline)
            
            
        
        .task {
            isLoading = true
            await viewModel.loadData{ _ in
                isLoading = false
                print("Profile task finished, summoner: \(viewModel.summoner?.puuid ?? "nil")")
            }
        }
        
        
        
        
       
    }
}


