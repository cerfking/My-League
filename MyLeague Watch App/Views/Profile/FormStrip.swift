//
//  Profile:FormStrip.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// One bar per game, oldest on the left and newest on the right,
/// so it reads like a timeline.
struct FormStrip: View {
    /// Newest first, as stored in the snapshot.
    let matches: [MatchSummary]

    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    var body: some View {
        HStack(spacing: 3) {
            // Identity is the match ID, so when a new game arrives the
            // existing bars slide left instead of all being redrawn.
            ForEach(matches.reversed()) { match in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.matchResult(won: match.didWin))
                    .frame(height: 12)
            }
        }
        // Dimmer in Always-On; the pattern still reads.
        .opacity(isLuminanceReduced ? 0.6 : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: Text {
        let wins = matches.count(where: \.didWin)
        return Text("Last \(matches.count) games: \(wins) wins, \(matches.count - wins) losses")
    }
}

#Preview {
    FormStrip(matches: LeagueSnapshot.sample.recentMatches)
}
