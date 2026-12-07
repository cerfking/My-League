//
//  InlineComplication.swift
//  LeagueComplications
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// One line of text, as at the top of faces like Utility or Modular.
/// Faces give it different widths, so the longest version that fits wins.
struct InlineComplication: View {
    let snapshot: LeagueSnapshot
    let streak: Streak

    var body: some View {
        ViewThatFits {
            Text("\(snapshot.record) · \(snapshot.winRateText) · \(streak.abbreviation)")
            Text("\(snapshot.record) · \(streak.abbreviation)")
            Text(snapshot.record)
        }
    }
}
