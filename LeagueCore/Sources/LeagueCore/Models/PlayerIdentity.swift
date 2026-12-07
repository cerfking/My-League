//
//  PlayerIdentity.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// Who to load games for. Phase 2 hardcodes one; Phase 3 receives it
/// from the iPhone.
public struct PlayerIdentity: Hashable, Codable, Sendable {
    public let gameName: String
    public let tagLine: String
    /// Riot's permanent player ID. Tied to your API key's app, so look it
    /// up with the same key you call the API with.
    public let puuid: String

    public init(gameName: String, tagLine: String, puuid: String) {
        self.gameName = gameName
        self.tagLine = tagLine
        self.puuid = puuid
    }
}
