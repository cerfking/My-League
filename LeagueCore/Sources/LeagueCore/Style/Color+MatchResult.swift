//
//  Color+MatchResult.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import SwiftUI

extension Color {
    /// The one place the win/loss palette is defined, used by the watch app
    /// and its complications. Blue for a win, matching the iPhone app and
    /// League's own client.
    public static func matchResult(won: Bool) -> Color {
        won ? .blue : .red
    }
}
