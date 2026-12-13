//
//  Logger+MyLeague.swift
//  MyLeague
//
//  The iOS app's logs. In Console.app, filter by subsystem `cerf.MyLeague`
//  (the watch app and LeagueCore log under the same subsystem).
//

import os

extension Logger {
    /// Loading Riot and Data Dragon data.
    static let data = Logger(subsystem: "cerf.MyLeague", category: "Data")
    /// Sending the Riot ID to the watch.
    static let watch = Logger(subsystem: "cerf.MyLeague", category: "Watch")
    /// Session timer alarms.
    static let alarms = Logger(subsystem: "cerf.MyLeague", category: "Alarms")
}
