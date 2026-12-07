//
//  LeagueSnapshot+Standings.swift
//  LeagueComplications
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import LeagueCore

// Short forms borrowed from sports standings tables, sized for complications.

extension LeagueSnapshot {
    /// "6-4": wins, then losses.
    var record: String { "\(wins)-\(losses)" }

    /// "60%".
    var winRateText: String {
        winRate.formatted(.percent.precision(.fractionLength(0)))
    }
}

extension Streak {
    /// "W3" for three wins in a row, "L2" for two losses.
    var abbreviation: String { "\(isWinning ? "W" : "L")\(length)" }
}
