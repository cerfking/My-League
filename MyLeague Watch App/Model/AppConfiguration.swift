//
//  AppConfiguration.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

enum AppConfiguration {
    /// Secrets.xcconfig → the RIOT_API_KEY build setting → this target's
    /// Info.plist → here. Empty if the Info row is missing, and then
    /// every request fails with "API key expired".
    static var riotAPIKey: String {
        Bundle.main.object(forInfoDictionaryKey: "RIOT_API_KEY") as? String ?? ""
    }
}
