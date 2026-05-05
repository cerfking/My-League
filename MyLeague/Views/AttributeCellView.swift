//
//  AttributeCellView.swift
//  MyLeague
//
//  Created by Sebastian on 5/13/24.
//

import SwiftUI

struct AttributeCellView: View {
    let attribute: String
    let value: String
    var body: some View {
        VStack {
            Text(value)
                .bold()
               
              
            Text(String(format: NSLocalizedString(attribute, comment: "")))
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(.top, 2)
                
        }
        
    }
}

#Preview {
    AttributeCellView(attribute: "HP", value: "590")
}
