//
//  Shared:ResultBadge.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// A small circle with W or L. The letter means color isn't the only signal.
struct ResultBadge: View {
    let didWin: Bool

    var body: some View {
        Text(didWin ? "W" : "L")
            .font(.system(size: 10, weight: .heavy))
            .frame(width: 16, height: 16)
            .background(Color.matchResult(won: didWin), in: .circle)
            .overlay(Circle().stroke(.black, lineWidth: 1.5))
            .accessibilityLabel(didWin ? "Win" : "Loss")
    }
}

#Preview {
    HStack {
        ResultBadge(didWin: true)
        ResultBadge(didWin: false)
    }
}
