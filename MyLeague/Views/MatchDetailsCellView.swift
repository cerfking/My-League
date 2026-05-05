//
//  MatchDetailsCellView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/24.
//

import SwiftUI
import Kingfisher
import DDSpiderChart
struct MatchDetailsCellView: View {
    @EnvironmentObject var versionManager: VersionManager
    @State private var isExpanded: Bool = false
    @State private var isPresented = false
 //   private let participant: ParticipantDto
 //   private var champion: Champion?
    @State var viewModel: MatchDetailsCellViewViewModel
    @State private var selectedChampionId: String?
    @State private var selectedProfileAccount: AccountDto?
    
    private var chartAxes: [String] {
         [
             NSLocalizedString("Income-String", comment: ""),
             NSLocalizedString("Damage-String", comment: ""),
             NSLocalizedString("DamageTaken-String", comment: ""),
             NSLocalizedString("Heal-String", comment: "")
         ]
     }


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
                                KFImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/img/\(viewModel.rune?.icon ?? "")"))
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
                            HStack {
                                Rectangle()
                                      .aspectRatio(1.0, contentMode: .fit)
                                      .foregroundColor(.cyan.opacity(0.55))
                                      .frame(width: 10)
                                Text("Individual-String")
                                    .font(.footnote)
                                    .padding(.trailing)
                                Rectangle()
                                      .aspectRatio(1.0, contentMode: .fit)
                                      .foregroundColor(.orange.opacity(0.25))
                                      .frame(width: 10)
                                Text("Teammates-String")
                                    .font(.footnote)
                            }
                            .padding(.top)
                            DDSpiderChart(
                                axes: chartAxes,
                                values: [
                                    DDSpiderChartEntries(values: [viewModel.getTeamIncomeRatio(), viewModel.getTeamDamageRatio(), viewModel.getTeamDamageTakenRatio(), viewModel.getTeamHealRatio()], color: Color.orange.opacity(0.25)),
                                    DDSpiderChartEntries(values: [viewModel.getIndividualIncomeRatio(), viewModel.getIndividualDamageRatio(), viewModel.getIndividualDamageTakenRatio(), viewModel.getIndividualHealRatio()], color: Color.cyan.opacity(0.55)),
                                ],
                                circleCount: 10,
                        
                                fontTitle: .boldSystemFont(ofSize: 18),
                                textColor: .secondary
                                
                            )
                            .frame(width: 150, height: 150)
                            .scaleEffect(0.5)
                            .offset(x: -10)
                            .padding()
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
