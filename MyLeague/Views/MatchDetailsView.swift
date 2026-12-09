//
//  MatchDetailView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/24.
//

import SwiftUI

struct MatchDetailsView: View {
    @EnvironmentObject var versionManager: VersionManager
    var viewModel: MatchDetailsViewViewModel
    @State private var champion: Champion?

    init(viewModel: MatchDetailsViewViewModel) {
        self.viewModel = viewModel
        
    }

    
    var body: some View {
       
       // NavigationStack {
                List {
                        ZStack {
                            if let splashId = champion?.id {
                                ChampionSplashView(championId: splashId)
                                    .mask(LinearGradient(gradient: Gradient(stops: [
                                                                       .init(color: .black, location: 0),
                                                                       .init(color: .clear, location: 1),
                                                                       .init(color: .black, location: 1),
                                                                       .init(color: .clear, location: 1)
                                                                   ]), startPoint: .top, endPoint: .bottom))
                            }
                         
                        
                            HStack {
                                Image(viewModel.match.info.gameMode)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 30, height: 30)
                                    .padding(.leading)
                                VStack(alignment: .leading) {
                                    Text("\(viewModel.match.info.gameMode)")
                                       // .padding(.leading, 40)
                                        .bold()
                                    Text("\(DateConvertor.shared.convert(timestamp: viewModel.match.info.gameStartTimestamp)) \(viewModel.match.info.gameDuration/60):\(viewModel.match.info.gameDuration%60) Min")
                                        .font(.footnote)
                                        .foregroundColor(.secondary)
                                       // .padding(.leading, 40)
                                }
                                
                                Spacer()
                                ZStack {
                                    RoundedRectangle(cornerRadius: 35)
                                        .foregroundColor(viewModel.participant.win ? .blue : .red)
                                        .frame(width: 70, height: 25)
                                        .padding()
                                    Text(viewModel.participant.win ? "Victory-String" : "Defeat-String")
                                        .bold()
                                        .foregroundStyle(.white)
                                        .font(.footnote)
                                }
                            }
                            .offset(y:70)
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                       
                        VStack {
                            HStack {
                                ZStack {
                                    Circle()
                                        .foregroundColor(viewModel.participant.win ? .blue : .red)
                                        .containerRelativeFrame(.horizontal) { width, _ in width * 0.12 }
                                    Text("Team-String")
                                        .foregroundStyle(.white)
                                        .bold()
                                        .font(.caption)
                                        
                                }
                               
                                Spacer()
                                Text(viewModel.getTeamKDA())
                                    .font(.footnote)
                                    .bold()
                                Text("KDA")
                                    .font(.footnote)
                                    .padding(.horizontal)
                                Text(viewModel.getOpponentKDA())
                                    .font(.footnote)
                                    .bold()
                                Spacer()
                                ZStack {
                                    Circle()
                                        .foregroundColor(viewModel.participant.win ? .red : .blue)
                                        .containerRelativeFrame(.horizontal) { width, _ in width * 0.12 }
                                    Text("Enemy-String")
                                        .foregroundStyle(.white)
                                        .bold()
                                        .font(.caption2)
                                        
                                }
                                
                            }
                            Text("GameStarted-String \(DateConvertor.shared.convertToMin(timestamp: viewModel.match.info.gameStartTimestamp))")
                                .font(.caption)

                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color(uiColor: .secondarySystemBackground))
                        HStack {
                            Text("MyTeam-String")
                                .bold()
                                .font(.callout)
                               // .padding(.horizontal)
                            Spacer()
                            Text("KDA")
                                .font(.footnote)
                                //.padding(.horizontal)
        
                        }
                        .listRowBackground(Color(uiColor: .tertiaryLabel))
                        .listRowSeparator(.hidden)
                       
                        //.listRowBackground(Color(red: 37/255, green: 35/255, blue: 36/255))
                        //.listRowBackground(Color(uiColor: .secondarySystemBackground))
        
                    MatchDetailsCellView(viewModel: MatchDetailsCellViewViewModel(participant: viewModel.participant, match: viewModel.match, championModel: viewModel.championModel, runeModel: viewModel.runeModel, summonerModel: viewModel.summonerModel))
                    
                        //.listRowBackground(Color(red: 73/255, green: 70/255, blue: 71/255))
                        .listRowBackground(Color(uiColor: .tertiarySystemBackground))
                        .listRowSeparator(.hidden)
                     
                
                    ForEach(viewModel.myTeamParticipants, id: \.participantId) { (participant: ParticipantDto) in
                 
                        MatchDetailsCellView(viewModel: MatchDetailsCellViewViewModel(participant: participant, match: viewModel.match, championModel: viewModel.championModel, runeModel: viewModel.runeModel, summonerModel: viewModel.summonerModel))
                            .listRowBackground(Color(uiColor: .secondarySystemBackground))
                            .listRowSeparator(.hidden)
                         

                    

                    }
                   // .listRowBackground(Color(red: 29/255, green: 28/255, blue: 29/255))
                    HStack {
                        Text("Opponent-String")
                            .font(.callout)
                            .bold()
                           // .padding(.horizontal)
                        Spacer()
                        Text("KDA")
                            .font(.footnote)
                            //.padding(.horizontal)
                    }
                    //.frame(height: 15)
                    //.listRowBackground(Color(red: 37/255, green: 35/255, blue: 36/255))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color(uiColor: .tertiaryLabel))
                
                    ForEach(viewModel.opponentParticipants, id: \.participantId) { (participant: ParticipantDto) in
                        MatchDetailsCellView(viewModel: MatchDetailsCellViewViewModel(participant: participant, match: viewModel.match, championModel: viewModel.championModel, runeModel: viewModel.runeModel, summonerModel: viewModel.summonerModel))
                            .listRowBackground(Color(uiColor: .secondarySystemBackground))
                            .listRowSeparator(.hidden)
                    }
                   // .listRowBackground(Color(red: 29/255, green: 28/255, blue: 29/255))
                   
                   
                }
                
                .listStyle(.plain)
                .listRowSeparator(.hidden)
                .navigationTitle("MatchDetails-String")
                .navigationBarTitleDisplayMode(.inline)
       // }
            .toolbar(.hidden, for: .tabBar)
            .task {
                champion = await viewModel.getChampion()
            }
        
       
 
   
        
    }
}
