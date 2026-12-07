//
//  PlayerIdentity+ApplicationContext.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

// The iPhone sends your Riot ID to the watch with WatchConnectivity's
// application context: a dictionary of property-list values (strings,
// numbers, dates...), not Codable types. Both apps use this one file,
// so the keys can't drift apart.

extension PlayerIdentity {
    private enum Key {
        static let gameName = "gameName"
        static let tagLine = "tagLine"
        static let puuid = "puuid"
    }

    /// What the iPhone passes to `updateApplicationContext(_:)`.
    public var applicationContext: [String: Any] {
        [Key.gameName: gameName, Key.tagLine: tagLine, Key.puuid: puuid]
    }

    /// What the watch builds from a received context. nil if anything is
    /// missing, e.g. the empty context a watch has before the iPhone has
    /// ever sent one.
    public init?(applicationContext context: [String: Any]) {
        guard
            let gameName = context[Key.gameName] as? String,
            let tagLine = context[Key.tagLine] as? String,
            let puuid = context[Key.puuid] as? String,
            !puuid.isEmpty
        else { return nil }
        self.init(gameName: gameName, tagLine: tagLine, puuid: puuid)
    }
}
