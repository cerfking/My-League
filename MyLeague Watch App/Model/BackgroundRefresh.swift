//
//  BackgroundRefresh.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import os
import WatchKit

/// Asks watchOS to wake the app now and then to look for new games.
///
/// The system decides when it actually runs: at most about 4 times an hour,
/// and only that often while a complication is on the active watch face.
enum BackgroundRefresh {
    /// Ties the request to the scene's `.backgroundTask(.appRefresh(_:))`.
    static let identifier = "cerf.MyLeague.refresh"

    /// A League game takes 25 to 35 minutes, so checking more often than
    /// this would mostly find nothing.
    static let interval: TimeInterval = 30 * 60

    /// `nonisolated` so the background task, which isn't on the main actor,
    /// can log too. Logger is safe to use from any thread.
    nonisolated static let log = Logger(subsystem: "cerf.MyLeague", category: "Background")

    /// Only one request can be pending: this replaces the previous one, so
    /// the next wake-up is always `interval` after the latest refresh.
    static func scheduleNext() {
        WKApplication.shared().scheduleBackgroundRefresh(
            withPreferredDate: .now.addingTimeInterval(interval),
            userInfo: identifier as NSString
        ) { @Sendable error in
            // Called on a background queue.
            if let error {
                log.error("Couldn't schedule a background refresh: \(error.localizedDescription, privacy: .public)")
            }
        }
    }
}
