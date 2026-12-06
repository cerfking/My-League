//
//  ChampionView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/25.
//

import SwiftUI


struct ChampionView: View {
    @EnvironmentObject var versionManager: VersionManager
   // private let champion: Champion
    @State var viewModel: ChampionViewViewModel
    @State var isPresented = false
    @State var level: Int = 1
    @State private var selectedTab = 0
    @State private var isLoading = false
    
    @State private var selectedItem: ChampionSpell? // State variable for the selected item
   
    init(viewModel: ChampionViewViewModel, isPresented: Bool = false) {
        self.viewModel = viewModel
        self.isPresented = isPresented
    }
    
    var body: some View {
        
     
            ZStack {
                ScrollView {
                    VStack {
                        ZStack(alignment:.bottom) {
                            ChampionSplashView(championId: viewModel.champion.id)
                            Rectangle()
                                .foregroundColor(.clear)
                                .background(LinearGradient(gradient: Gradient(colors: [.clear, .black]), startPoint: .top, endPoint: .bottom))
                            
                            
                            VStack() {
                                Text(viewModel.champion.title.uppercased())
                                    .bold()
                                    .foregroundStyle(.white)
                                    .font(.headline)
                                
                                   
                                Text(viewModel.champion.name.uppercased())
                                    .bold()
                                    .foregroundStyle(.white)
                                    .font(.largeTitle)
    
                            }
                            
                            
                        }
                        HStack {
                            Spacer()
                           
                            NavigationLink(destination: ChampionSkinsView(viewModel: ChampionSkinsViewViewModel(champion: viewModel.champion))
                                .environmentObject(self.versionManager)) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 15)
                                            .foregroundStyle(Color(uiColor: .secondarySystemBackground))
                                        
                                           
                                        Text("Skins-String")
                                            //.foregroundStyle(.white)
                                            .font(.footnote)
                                            .padding(.horizontal)
                                        
                                    }
                             
                                    
                            }
                            .frame(width: 70, height: 30)
                            .buttonStyle(PlainButtonStyle())
                            .padding(.trailing)
                        }
                       
                        HStack {
                            Button {
                                
                                viewModel.selectedPassive = viewModel.champion.passive
                                viewModel.selectedSpell = nil
                                isLoading = true
                                selectedItem = ChampionSpell(id: "", name: viewModel.champion.passive.name, description: viewModel.champion.passive.description, cooldownBurn: "", costBurn: "", image: viewModel.champion.passive.image, rangeBurn: "")
                                DispatchQueue.main.asyncAfter(deadline: .now()) {
                                    isLoading = false
                                    self.isPresented = true     // << here !!
                                }
                          
                            } label: {
                                PassiveView(passive: viewModel.champion.passive)
                            }
                            .padding(3)
                            
                            
                            
                            
                            ForEach(Array(viewModel.champion.spells.enumerated()), id: \.element.id) { index, spell in
                                Button {
                                    viewModel.selectedSpell = spell
                                    viewModel.selectedPassive = nil
                                    isLoading = true
                                    selectedItem = spell
                                    DispatchQueue.main.asyncAfter(deadline: .now()) {
                                       
                                        self.isPresented = true
                                        isLoading = false// << here !!
                                    }
                                   // selectedSpell = spell
                                    //handleButtonTap(spell: spell, passive: nil)
                                    
                                } label: {
                                    SpellView(spell: spell)
                                }
                                .padding(3)
                                .id(spell.id)
                            }
                          
                        }
                        
                        .padding()
                        CustomTabBar(selectedTab: $selectedTab)
                     
                        if selectedTab == 0 {
                            ChampionInfoView(viewModel: viewModel)
                        } else if selectedTab == 1 {
                            ChampionMasteryView(viewModel: ChampionMasteryViewViewModel(puuid:
                                                                                        AppGroupStorage.shared.puuid, championId: viewModel.champion.key))
                        }

                    }
                   
                  
                }
                
                .scrollIndicators(.never)
                
                if isLoading {
                    RoundedRectangle(cornerRadius: 10)
                        .frame(width:120, height:120)
                        .foregroundColor(Color(uiColor: .secondarySystemBackground).opacity(0.7))
                    ProgressView("Loading")
                }
            }
            
            .navigationTitle(viewModel.champion.name)
            .navigationBarTitleDisplayMode(.inline)
           
          
           
            
                  
                
               
                  
            
        
        .sheet(isPresented: $isPresented) {
            if let selectedSpell = viewModel.selectedSpell {
                PlaceholderContent(isPresented: $isPresented, viewModel: SpellDetailsViewViewModel(champion: viewModel.champion, spell: selectedSpell))
                    .presentationDetents([.fraction(0.75)])
                    .presentationBackground(.thinMaterial)
                    .presentationCornerRadius(50)
                    .environmentObject(self.versionManager)
            }
            else if let selectedPassive = viewModel.selectedPassive {
                PlaceholderContent(isPresented: $isPresented, viewModel: SpellDetailsViewViewModel(champion: viewModel.champion, passive: selectedPassive))
                    .presentationDetents([.fraction(0.75)])
                    .presentationBackground(.thinMaterial)
                    .presentationCornerRadius(50)
                    .environmentObject(self.versionManager)
            }
           
          
        }
        .toolbar(.hidden, for: .tabBar)
//        .sheet(item: $selectedItem, onDismiss: {
//            // Reset the state after the sheet is dismissed
//            DispatchQueue.main.async {
//                print("rere")
//                isLoading = false
//                selectedItem = nil
//                viewModel.selectedSpell = nil
//                viewModel.selectedPassive = nil
//            }
//        }) { item in
//                        if let spell = viewModel.selectedSpell {
//                            PlaceholderContent(isPresented: .constant(true), viewModel: SpellDetailsViewViewModel(champion: viewModel.champion, spell: spell))
//                                .environmentObject(self.versionManager)
//                        } else if let passive = viewModel.selectedPassive {
//                            PlaceholderContent(isPresented: .constant(true), viewModel: SpellDetailsViewViewModel(champion: viewModel.champion, passive: viewModel.champion.passive))
//                                .environmentObject(self.versionManager)
//                        }
//                    }
//
        }
    

    
}



