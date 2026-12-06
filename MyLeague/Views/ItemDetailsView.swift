//
//  ItemDetailsView.swift
//  MyLeague
//
//  Created by Sebastian on 5/17/24.
//

import SwiftUI



struct ItemDetailsView: View {
    @Binding var isPresented: Bool
    @State var viewModel: ItemDetailsViewViewModel
  
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                if let item = viewModel.item {
                    ItemView(itemId: Int(viewModel.itemID) ?? 1001)
                        .frame(width: 80, height: 80)
                       
                        .cornerRadius(30)
                    VStack(alignment: .leading) {
                        Text(item.name)
                            .font(.headline)
                            .bold()
                            //.padding(.bottom)
                        Text("Buy:\(item.gold.total)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("Sell:\(item.gold.sell)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                      
                    }
                    .padding(.leading)
                    
                }
            }
            .padding(.bottom)
                if let item = viewModel.item {
                    Text(item.plaintext)
                        .lineSpacing(5)
                        .font(.footnote)
                }
            
            
        }
        .task {
            await viewModel.loadItem()
        }
      
       
    }
}


