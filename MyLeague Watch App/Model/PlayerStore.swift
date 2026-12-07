//
//  PlayerStore.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import LeagueCore

/// Remembers who's signed in between launches.
///
/// WatchConnectivity also keeps the last context, but only hands it over
/// after activation finishes. Saving it here means launch can show your
/// saved games straight away, and Phase 5's background refresh knows who
/// to load without waiting for the iPhone.
nonisolated struct PlayerStore {
    private let defaults: UserDefaults
    private let key = "signedInPlayer"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> PlayerIdentity? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(PlayerIdentity.self, from: data)
    }

    func save(_ player: PlayerIdentity) {
        defaults.set(try? JSONEncoder().encode(player), forKey: key)
    }
}
