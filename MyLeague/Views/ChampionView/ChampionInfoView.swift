//
//  ChampionInfoView.swift
//  MyLeague
//
//  Created by Sebastian on 5/18/24.
//

import SwiftUI



struct ChampionInfoView: View {
    @EnvironmentObject var versionManager: VersionManager
   // private let champion: Champion
    @State var viewModel: ChampionViewViewModel
   
    @State var level: Int = 1
    
  
   // @State var selectedSpell: ChampionSpell?
   // @State var selectedPassive: ChampionPassive?
//    init(champion: Champion) {
//        self.champion = champion
//
//    }
    init(viewModel: ChampionViewViewModel) {
        self.viewModel = viewModel
       
    }
    
    var body: some View {
        
          
                VStack {
        
                    Stepper(value: $level, in: 1...18) {
                        HStack {
                            Text("Attributes-String")
                                .font(.title2)
                                .bold()
                                //.padding(.leading)
                            Spacer()
                            Text("Level-String\(String(level))")
                                .font(.footnote)
                                .padding(.trailing)
                        }
                        
                    }
                    .padding(.horizontal)
                    Grid {
                        GridRow {
                            AttributeCellView(attribute: "AttackDamage-String", value: String(viewModel.getAttackDamage(level: level)))
                            AttributeCellView(attribute: "AttackSpeed-String", value: String(viewModel.getAttackSpeed(level: level)))
                            AttributeCellView(attribute: "AttackRange-String", value: String(viewModel.champion.stats.attackrange))
                            AttributeCellView(attribute: "Speed-String", value: String(viewModel.champion.stats.movespeed))
                        }
                        .padding(.vertical)
                        GridRow {
                            AttributeCellView(attribute: "HP-String", value: String(viewModel.getHP(level: level)))
                            AttributeCellView(attribute: "Magic-String", value: String(viewModel.getMagic(level: level)))
                            AttributeCellView(attribute: "Armor-String", value: String(viewModel.getArmor(level: level)))
                            AttributeCellView(attribute: "SpellBlock-String", value: String(viewModel.getSpellBlock(level: level)))
                        }
                    }
                    HStack {
                        Text("BackgroundStory-String")
                            .font(.title2)
                            .bold()
                        Spacer()
                    }
                    .padding()
                    Text(viewModel.champion.lore)
                        .font(.footnote)
                        .lineSpacing(5)
                        .padding(.horizontal)
                  
                    VStack(alignment: .leading){
                        HStack {
                            Text("\(viewModel.champion.name)")
                                .font(.title2)
                                .bold()
                            Text("Playguide")
                                .foregroundColor(.blue)
                                .font(.title2)
                                .bold()
                            Spacer()
                        }
                        .padding()
                        ForEach(viewModel.champion.allytips, id: \.self) {tip in
                            Text(tip)
                                .font(.footnote)
                                .lineSpacing(5)
                                .padding(.horizontal)
                                .padding(.bottom)
                        }
                    }
                    VStack(alignment: .leading) {
                        HStack {
                            Text("\(viewModel.champion.name)")
                                .font(.title2)
                                .bold()
                            Text("Playguide")
                                .foregroundColor(.red)
                                .font(.title2)
                                .bold()
                            Spacer()
                        }
                        .padding()
                        ForEach(viewModel.champion.enemytips, id: \.self) {tip in
                            Text(tip)
                                .font(.footnote)
                                .lineSpacing(5)
                                .padding(.horizontal)
                                .padding(.bottom)
                        }
                    }
                   
                   
                }
                
            }

}

struct HeightPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}


