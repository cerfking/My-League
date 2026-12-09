//
//  MatchDetailsCellView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/24.
//

import SwiftUI
struct MatchDetailsCellView: View {
    @EnvironmentObject var versionManager: VersionManager
    @State private var isExpanded: Bool = false
    @State private var isPresented = false
 //   private let participant: ParticipantDto
 //   private var champion: Champion?
    @State var viewModel: MatchDetailsCellViewViewModel
    @State private var selectedChampionId: String?
    @State private var selectedProfileAccount: AccountDto?
    
    /// Chart and legend colors: the player in teal, their team's average in coral.
    private static let individualColor = Color(red: 0.25, green: 0.8, blue: 0.8)
    private static let teamColor = Color(red: 0.95, green: 0.45, blue: 0.35)


    init(viewModel: MatchDetailsCellViewViewModel) {
        self.viewModel = viewModel
    }
    var body: some View {
   
            
        VStack {
            HStack {

                if let champion = viewModel.champion {
                     //   ZStack {
                            ZStack(alignment: .bottom) {
                                
                                Button {
                                    selectedChampionId = champion.id
                                } label: {
                                    ChampionSquareView(champion: champion)
                                        .frame(width: 55)
                                }
                                .buttonStyle(.plain)
                                
                                
                               
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .frame(width:20, height:15)
                                        .foregroundColor(Color(red: 36/255, green: 36/255, blue: 36/255))
                                    Text("\(viewModel.participant.champLevel)")
                                        .foregroundStyle(.white)
                                        .bold()
                                        .font(.footnote)
                                        
                                }
                                .offset(y:8)
                            }

                    }
                    
                    VStack {
                        HStack {
                            
                            Button {
                                selectedProfileAccount = AccountDto(
                                        puuid: viewModel.participant.puuid,
                                        gameName: viewModel.participant.riotIdGameName ?? "",
                                        tagLine: viewModel.participant.riotIdTagline ?? ""
                                    )
                            } label: {
                                Text(viewModel.participant.riotIdGameName ?? "")
                                    .bold()
                                    .font(.footnote)
                            }
                            .buttonStyle(.plain)
//                            Text(viewModel.participant.riotIdGameName ?? "")
//                                .bold()
//                                .font(.footnote)
                            Spacer()
                            Text("\(viewModel.participant.kills)/\(viewModel.participant.deaths)/\(viewModel.participant.assists)")
                                .font(.footnote)
                           
                        }
                        .contentShape(Rectangle())
                        
                        HStack {
                            if let summoner1 = viewModel.summoner1, let summoner2 = viewModel.summoner2 {
                                AsyncImage(url: URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/spell/\(summoner1.id).png"), content: { image in
                                        image
                                            .resizable()
                                            .scaledToFit()
                                            .aspectRatio(contentMode: .fit)
                                            .clipShape(.circle)
                                            .frame(width: 20)
                                    })
                                    {
                                        EmptyView()
                                    }
                                AsyncImage(url: URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/spell/\(summoner2.id).png"), content: { image in
                                        image
                                            .resizable()
                                            .scaledToFit()
                                            .aspectRatio(contentMode: .fit)
                                            .clipShape(.circle)
                                            .frame(width: 20)
                                    })
                                    {
                                        EmptyView()
                                    }
                             //   if let rune = viewModel.rune {
                                RemoteImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/img/\(viewModel.rune?.icon ?? "")"))
                                        .resizable()
                                        .scaledToFit()

                                        .clipShape(.circle)
                                        .frame(width: 25)
                          //      }
                                
                                
                            }
                            
                            Spacer()
                           
                            ForEach(Array(viewModel.itemIDs.enumerated()), id: \.offset) { index, itemId in
                                ItemView(itemId: itemId)
                                    .frame(width: 20)
                            }
                        }
                        .contentShape(Rectangle())
                       
                    }
                    .onTapGesture {
                    self.isExpanded.toggle()
                    }
                    
                    
                }
                
           
                if isExpanded {
                    HStack {
                        VStack(alignment: .leading) {
                            HStack(spacing: 12) {
                                ChartLegendItem(title: "Individual-String", color: Self.individualColor)
                                ChartLegendItem(title: "Teammates-String", color: Self.teamColor)
                            }
                            .padding(.top)
                            let stats = viewModel.chartStats
                            SpiderChart(
                                axes: stats.map { .init(name: $0.name, value: $0.value) },
                                series: [
                                    .init(values: stats.map(\.teamAverage), color: Self.teamColor),
                                    .init(values: stats.map(\.individual), color: Self.individualColor),
                                ]
                            )
                            .frame(width: 190, height: 180)
                            .padding(.vertical, 8)
                        }
                       
                        VStack(alignment: .leading, spacing: 6) {
                            Text("MinionsKilled-String\(String(viewModel.participant.totalMinionsKilled))")
                                .font(.footnote)
                            Text("GoldEarned-String\(String(viewModel.participant.goldEarned))")
                                .font(.footnote)
                            Text("PhysicalDamage-String\(String(viewModel.participant.physicalDamageDealtToChampions))")
                                .font(.footnote)
                            Text("MagicDamage-String\(String(viewModel.participant.magicDamageDealtToChampions))")
                                .font(.footnote)
                            Text("TrueDamage-String\(String(viewModel.participant.trueDamageDealtToChampions))")
                                .font(.footnote)
                            Text("TotalDamage-String\(String(viewModel.participant.totalDamageDealtToChampions))")
                                .font(.footnote)
                        }
                    }
                    .onTapGesture {
                        
                    self.isExpanded.toggle()
                    }
                   // .contentShape(Rectangle())
                    
                   
                   
                    
                            
                }
             
            }
        .navigationDestination(item: $selectedChampionId) { championId in
            if let champion = viewModel.champion, champion.id == championId {
                ChampionView(viewModel: ChampionViewViewModel(champion: champion))
            }
            
            
        }
        .navigationDestination(item: $selectedProfileAccount) { account in
            ProfileView(
                    viewModel: ProfileViewViewModel(
                        account: account,
                        championModel: viewModel.championModel,
                        summonerModel: viewModel.summonerModel,
                        versionManager: versionManager
                    )
                )
        }
        .task {
            await viewModel.loadChampion()
            await viewModel.loadRune()
            await viewModel.loadSummonerSpells()
        }
   
    }
}

/// A legend entry: a swatch styled like its chart shape, then the title.
private struct ChartLegendItem: View {
    let title: LocalizedStringKey
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color.opacity(0.25))
                .stroke(color, lineWidth: 1.5)
                .frame(width: 10, height: 10)
            Text(title)
                .font(.footnote)
        }
    }
}
