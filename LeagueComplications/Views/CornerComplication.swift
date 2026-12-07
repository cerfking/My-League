//
//  CornerComplication.swift
//  LeagueComplications
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI
import WidgetKit

/// Win rate in the corner, and a gauge of wins out of games curving along
/// the edge of the screen.
struct CornerComplication: View {
    let snapshot: LeagueSnapshot

    var body: some View {
        Text(snapshot.winRateText)
            .widgetCurvesContent()
            .widgetLabel {
                Gauge(value: Double(snapshot.wins), in: 0...Double(snapshot.recentMatches.count)) {
                    Text("Wins")
                } currentValueLabel: {
                    Text("\(snapshot.wins)")
                } minimumValueLabel: {
                    Text("0")
                } maximumValueLabel: {
                    Text("\(snapshot.recentMatches.count)")
                }
                .tint(Gradient(colors: [.matchResult(won: false), .matchResult(won: true)]))
            }
    }
}
