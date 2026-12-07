//
//  NoGamesComplication.swift
//  LeagueComplications
//
//  Created by Sebastian on 12/6/26.
//

import SwiftUI
import WidgetKit

/// Before the watch app has loaded any games.
struct NoGamesComplication: View {
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryInline:
            // Short: some faces set inline text in wide capitals.
            Label("MyLeague", systemImage: "gamecontroller.fill")
        case .accessoryRectangular:
            VStack(alignment: .leading) {
                Text("MyLeague")
                    .font(.headline)
                    .widgetAccentable()
                Text("Open the app to load your games.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .accessoryCorner:
            Image(systemName: "gamecontroller.fill")
                .widgetLabel("MyLeague")
        default:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "gamecontroller.fill")
            }
        }
    }
}
