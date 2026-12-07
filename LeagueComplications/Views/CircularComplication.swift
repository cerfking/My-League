//
//  CircularComplication.swift
//  LeagueComplications
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// A ring from red (losing) to blue (winning) with a dot at your win rate,
/// your record in the middle, and your streak in the gap at the bottom.
struct CircularComplication: View {
    let snapshot: LeagueSnapshot
    let streak: Streak

    var body: some View {
        Gauge(value: snapshot.winRate) {
            Text(streak.abbreviation)
        } currentValueLabel: {
            Text(snapshot.record)
        }
        .gaugeStyle(.accessoryCircular)
        .tint(Gradient(colors: [.matchResult(won: false), .matchResult(won: true)]))
    }
}
