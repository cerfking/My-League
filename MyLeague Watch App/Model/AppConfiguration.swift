//
//  AppConfiguration.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import LeagueCore

enum AppConfiguration {
    /// Secrets.xcconfig → the RIOT_API_KEY build setting → this target's
    /// Info.plist → here. Empty if the Info row is missing, and then
    /// every request fails with "API key expired".
    static var riotAPIKey: String {
        Bundle.main.object(forInfoDictionaryKey: "RIOT_API_KEY") as? String ?? ""
    }

    /// Phase 2 only: you, hardcoded. Phase 3 gets this from the iPhone.
    static let player = PlayerIdentity(
        gameName: "RunningCoconut",
        tagLine: "NA1",
        puuid: "ufLHHGThkFK-xlzwVZpB_N-fvhX_Od03iR79BH-cYal6TqQozshOKXGJ2o15dcFTsfmSO_PD2MAHCg"
    )
}
