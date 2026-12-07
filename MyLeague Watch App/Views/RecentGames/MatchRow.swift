//
//  RecentGames:MatchRow.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

struct MatchRow: View {
    let match: MatchSummary

    var body: some View {
        HStack(spacing: 8) {
            ChampionIcon(championKey: match.championKey)
                .frame(width: 36, height: 36)
                .overlay(alignment: .bottomTrailing) {
                    ResultBadge(didWin: match.didWin)
                        .offset(x: 3, y: 3)
                }
            VStack(alignment: .leading, spacing: 1) {
                Text(match.championName)
                    .font(.headline)
                    .lineLimit(1)
                Text("\(match.kills)/\(match.deaths)/\(match.assists)")
                    .font(.footnote.monospacedDigit())
                Text(match.endDate, format: .relative(presentation: .named, unitsStyle: .abbreviated))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        // VoiceOver reads the row as one item instead of four.
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        MatchRow(match: LeagueSnapshot.sample.recentMatches[0])
        MatchRow(match: LeagueSnapshot.sample.recentMatches[3])
    }
}
