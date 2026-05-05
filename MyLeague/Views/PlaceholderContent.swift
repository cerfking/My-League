//
//  PlaceholderContent.swift
//  MyLeague
//
//  Created by Sebastian on 5/13/24.
//

import SwiftUI

struct PlaceholderContent: View {
    @Binding var isPresented: Bool
    @State var viewModel: SpellDetailsViewViewModel
   // let championSpell: ChampionSpell
    
    var body: some View {
        VStack(alignment: .center) {
            ScrollView(.vertical) {
                VStack(alignment: .leading) {
                    HStack {
                        if let spell = viewModel.spell {
                            SpellView(spell: spell)
                                .frame(width: 80, height: 80)
                               
                                .cornerRadius(30)
                            VStack(alignment: .leading) {
                                Text(spell.name)
                                    .font(.headline)
                                    .bold()
                                    //.padding(.bottom)
                                Text("Cooldown-String\(spell.cooldownBurn)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("Cost-String\(spell.costBurn)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("Range-String\(spell.rangeBurn)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.leading)
                            
                        } else if let passive = viewModel.passive {
                            PassiveView(passive: passive)
                                .frame(width: 80, height: 80)
                                .cornerRadius(30)
                            Text(passive.name)
                                .font(.title2)
                                .bold()
                                .padding(.bottom)
                                .padding(.leading)
                             
                            
                           
                        }
                    }
                    .padding(.bottom)
                   
                      
                      //  Text(viewModel.spell.name).font(.system(size: 28, weight: .bold))
                       // Text("A nice and brief description")
                        if let spell = viewModel.spell {
                           
                            Text(spell.description.replacingBrTags().toPlainText())
                                .lineSpacing(5)
                                .font(.footnote)
                            
        //                    Text(viewModel.spell?.description ?? "")
        //                        .lineSpacing(5)
        //                        .font(.footnote)
                              
                              
                        } else if let passive = viewModel.passive {
                            Text(passive.description.replacingBrTags().toPlainText())
                                .lineSpacing(5)
                                .font(.footnote)
                              
                        }
                }
                
            }
            
            Spacer()
           
                VideoViewRepresented(mediaUrl: $viewModel.videoURL)
               
                
             
                               
                
                
                   
                .frame(width: UIScreen.main.bounds.width * 0.9 ,height: UIScreen.main.bounds.width * 0.6)
                    
            
                    
                    .padding(.top)
                    .padding(.bottom)
           // Spacer()
            
            
        }
        .padding()
        
       
       
           
    }
}

