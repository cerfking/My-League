//
//  RectangularComplication.swift
//  LeagueComplications
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI
import WidgetKit

/// Record and streak, a bar per game, then your last game.
/// This is also how the complication looks in the Smart Stack.
struct RectangularComplication: View {
    let snapshot: LeagueSnapshot
    let streak: Streak

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text("\(snapshot.record) · \(streak.abbreviation)")
                    .font(.headline)
                    // Takes the face's color when the face tints everything.
                    .widgetAccentable()
                Spacer(minLength: 4)
                Text(snapshot.winRateText)
                    .foregroundStyle(.secondary)
            }
            ResultBars(matches: snapshot.recentMatches)
                .frame(height: 12)
            if let newest = snapshot.recentMatches.first {
                LastGameLine(match: newest)
            }
        }
    }
}

/// One bar per game, oldest on the left like the app's form strip.
/// Losses are shorter as well as red, so they stand out even when the face
/// draws everything in one color; wins take the face's accent color there.
struct ResultBars: View {
    let matches: [MatchSummary]

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(matches.reversed()) { match in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.matchResult(won: match.didWin))
                    .frame(height: match.didWin ? 12 : 5)
                    .widgetAccentable(match.didWin)
            }
        }
    }
}

/// "Ahri 8/2/10   1 hour ago".
struct LastGameLine: View {
    let match: MatchSummary

    var body: some View {
        HStack(spacing: 4) {
            Text("\(match.championName) \(match.kills)/\(match.deaths)/\(match.assists)")
                .lineLimit(1)
            Spacer(minLength: 0)
            // Counts up by itself, with no timeline reloads.
            Text(.currentDate, format: .reference(
                to: match.endDate,
                allowedFields: [.day, .hour, .minute],
                maxFieldCount: 1
            ))
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
        .font(.caption)
    }
}
