//
//  ChampionSkinsView.swift
//  MyLeague
//
//  Created by Sebastian on 5/22/24.
//

import SwiftUI

struct ChampionSkinsView: View {
    @EnvironmentObject var versionManager: VersionManager
    @State var viewModel: ChampionSkinsViewViewModel
    @State var num: Int = 0
    @State var scrollPosition: Int?
    
    var body: some View {
        VStack {
            ChampionSquareView(champion: viewModel.champion)
                .frame(width: 50)
               
            Text(viewModel.champion.name)
                .bold()
                .foregroundStyle(.white)
            GeometryReader { proxy in
                
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(viewModel.champion.skins) { skin in
                            if skin.parentSkin == nil {
                                VStack {
                                    SingleSkinView(champion: viewModel.champion, num: skin.num)
                                        
                                    Text(skin.name)
                                        .foregroundStyle(.white)
                                        .font(.callout)
                                        .bold()
                                }.id(skin.num)
                                    .frame(width: UIScreen.main.bounds.width * 0.6)
                               
                                  //  .containerRelativeFrame(.horizontal, count: 1, spacing: 10)
                                    
                                    .scrollTransition { content, phase in
                                        content
                                            .opacity(phase.isIdentity ? 1.0 : 0.8)
                                            .scaleEffect(phase.isIdentity ? 1 : 0.8)
                                            .offset(y: phase.isIdentity ? 0 : 10)
                                      
                                    }
                            }
                            

                        }

                    }
                    .padding(.horizontal, (proxy.size.width - UIScreen.main.bounds.width * 0.6)/2)
                    .scrollTargetLayout()
                }
                .scrollIndicators(.never)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $scrollPosition)
                
            }
            
            
           
        }
        .background(SingleSkinView(champion: viewModel.champion, num: scrollPosition ?? 0)
            .blur(radius: 40)
            .scaledToFill()
        )
        
        
    }
}

