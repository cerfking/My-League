//
//  MatchCardView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/21.
//

import SwiftUI
import Kingfisher
struct MatchCardView: View {
    @State var viewModel: MatchCardViewViewModel
    @EnvironmentObject var versionManager: VersionManager

    init(viewModel: MatchCardViewViewModel) {
        self.viewModel = viewModel
    }
    var body: some View {

            ZStack {
              
                        RoundedRectangle(cornerRadius: 10)
                            .foregroundColor(Color(uiColor: .secondarySystemBackground))
                        VStack {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(viewModel.match.info.gameMode)
                                        .bold()
                                        //.font(.footnote)
                                    Text("\(DateConvertor.shared.convert(timestamp: viewModel.match.info.gameStartTimestamp)) \(viewModel.match.info.gameDuration/60):\(viewModel.match.info.gameDuration%60) Min")
                                        .font(.caption)
                                        .bold()
                                        .foregroundStyle(.secondary)
                                        
                                }
                                
                                Spacer()
                                ZStack {
                                    RoundedRectangle(cornerRadius: 35)
                                        .foregroundColor(viewModel.participant.win ? .blue:.red)
                                        .frame(width: 70, height: 25)
                                        .padding(.horizontal)
                                    
                                    Text(viewModel.participant.win ? "Victory-String":"Defeat-String")
                                        .bold()
                                        .foregroundStyle(.white)
                                        .font(.footnote)
                                }
                            }
                            .padding(.top)
                            .padding(.horizontal)
                            
                            HStack {
                                ZStack(alignment: .bottomLeading) {
                                    if let champion = viewModel.champion {
                                        
                                      ChampionSplashView(championId: champion.id)
                                      
                                          .mask(LinearGradient(gradient: Gradient(stops: [
                                                                             .init(color: .black, location: 0),
                                                                             .init(color: .black, location: 0.7),
                                                                             .init(color: .clear, location: 1)
                                                                           
                                                                         ]), startPoint: .leading, endPoint: .trailing))
                                          .mask(LinearGradient(gradient: Gradient(stops: [
                                                                             .init(color: .black, location: 0),
                                                                             .init(color: .black, location: 0.7),
                                                                             .init(color: .clear, location: 1)
                                                                           
                                          ]), startPoint: .top, endPoint: .bottom))
                                        
                                    } else {
                                        ProgressView()
                                    }
                            
                                    HStack {
                                        
                                        Text(String(viewModel.participant.champLevel))
                                            .bold()
                                            .foregroundStyle(.white)
                                        
                                            
                                            .background(Circle().fill(Color(uiColor: .darkGray)))
                                        Text(viewModel.participant.championName)
                                            .bold()
                                            .foregroundStyle(.white)
                                           
                                           
                                        Spacer()
                                    }
                                    .padding()
                                }
                             
                              
                                    
                                
                               
                                VStack {
                                    HStack {
                                        ItemView(itemId: viewModel.participant.item0)
                                            .frame(width: 30)
                                        ItemView(itemId: viewModel.participant.item1)
                                            .frame(width: 30)
                                        ItemView(itemId: viewModel.participant.item2)
                                            .frame(width: 30)
                                    }
                                    HStack {
                                        ItemView(itemId: viewModel.participant.item3)
                                            .frame(width: 30)
                                        ItemView(itemId: viewModel.participant.item4)
                                            .frame(width: 30)
                                        ItemView(itemId: viewModel.participant.item5)
                                            .frame(width: 30)
                                    }
                                  
                                    HStack {
                                        if let summoner1 = viewModel.summoner1 {
                                            KFImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/spell/\(summoner1.id).png"))
                                                .resizable()
                                                .scaledToFit()
                                                
                                                .clipShape(.circle)
                                                .frame(width: 25)
                                           
                                        }
                                        if let summoner2 = viewModel.summoner2 {
                                            KFImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/spell/\(summoner2.id).png"))
                                                .resizable()
                                                .scaledToFit()
                                                
                                                .clipShape(.circle)
                                                .frame(width: 25)
                                          
                                        }
                                        
                                    }
                                }
                                .padding(.horizontal)
                                
                            }
                            
                          
                            HStack() {
                                Spacer()
                                Image("score")
                                    .scaleEffect(1.3)
                                    .padding(.trailing)
                                Text("\(viewModel.participant.kills)/\(viewModel.participant.deaths)/\(viewModel.participant.assists)")
                                    .bold()
                                    .font(.callout)
                                Spacer()
                                Image("minion")
                                   
                                    .scaleEffect(0.4)
                                    
                                Text("\(viewModel.participant.totalMinionsKilled)")
                                    .bold()
                                    .font(.callout)
                                Spacer()
                                Image("items")
                                    .scaleEffect(0.4)
                                Text("\(viewModel.participant.goldEarned)")
                                    .bold()
                                    .font(.callout)
                                Spacer()
                            }
                        }
                   // }
                }
            .task {
                await viewModel.loadChampion()
                await viewModel.loadSummonerSpells()
            }
            
    }
        
}
