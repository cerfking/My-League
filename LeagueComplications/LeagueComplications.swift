//
//  LeagueComplications.swift
//  LeagueComplications
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI
import WidgetKit

/// Your record and streak over the last 10 games, in every watch
/// complication size. The rectangular one also appears in the Smart Stack.
struct LeagueComplications: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: WatchShared.complicationKind,
            provider: LeagueTimelineProvider()
        ) { entry in
            LeagueComplicationView(entry: entry)
        }
        .configurationDisplayName("MyLeague")
        .description("Your record and streak over your last 10 games.")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
            .accessoryCorner,
        ])
    }
}

/// Picks the layout for the size the watch face asks for.
struct LeagueComplicationView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LeagueEntry

    var body: some View {
        Group {
            // `streak` is nil only when there are no games.
            if let snapshot = entry.snapshot, let streak = snapshot.streak {
                switch family {
                case .accessoryCircular:
                    CircularComplication(snapshot: snapshot, streak: streak)
                case .accessoryCorner:
                    CornerComplication(snapshot: snapshot)
                case .accessoryInline:
                    InlineComplication(snapshot: snapshot, streak: streak)
                default:
                    RectangularComplication(snapshot: snapshot, streak: streak)
                }
            } else {
                NoGamesComplication()
            }
        }
        .containerBackground(for: .widget) {
            // Watch faces leave this out; the Smart Stack shows it.
            if let newest = entry.snapshot?.recentMatches.first {
                LinearGradient(
                    colors: [Color.matchResult(won: newest.didWin).opacity(0.5), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
    }
}

#Preview("Circular", as: .accessoryCircular) {
    LeagueComplications()
} timeline: {
    LeagueEntry(date: .now, snapshot: .sample)
    LeagueEntry(date: .now, snapshot: .sampleLosing)
    LeagueEntry(date: .now, snapshot: nil)
}

#Preview("Rectangular", as: .accessoryRectangular) {
    LeagueComplications()
} timeline: {
    LeagueEntry(date: .now, snapshot: .sample)
    LeagueEntry(date: .now, snapshot: .sampleLosing)
    LeagueEntry(date: .now, snapshot: nil)
}

#Preview("Inline", as: .accessoryInline) {
    LeagueComplications()
} timeline: {
    LeagueEntry(date: .now, snapshot: .sample)
    LeagueEntry(date: .now, snapshot: nil)
}

#Preview("Corner", as: .accessoryCorner) {
    LeagueComplications()
} timeline: {
    LeagueEntry(date: .now, snapshot: .sample)
    LeagueEntry(date: .now, snapshot: .sampleLosing)
    LeagueEntry(date: .now, snapshot: nil)
}
