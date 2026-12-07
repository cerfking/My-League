//
//  LeagueRepository.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import os

/// Turns Riot's API into a `LeagueSnapshot` with as few requests as
/// possible, and keeps the last one on disk.
///
/// An actor, so two refreshes (launch and a button tap, say) can't write
/// the file at the same time, and its work runs off the main thread.
public actor LeagueRepository {
    /// How many recent games the watch keeps.
    static let matchCount = 10

    private let service: any RiotService
    private let store: SnapshotStore

    /// In Console.app, filter on subsystem `cerf.MyLeague`.
    private static let log = Logger(subsystem: "cerf.MyLeague", category: "Refresh")

    /// What the app uses.
    public init(apiKey: String, store: SnapshotStore) {
        self.init(service: LiveRiotService(apiKey: apiKey), store: store)
    }

    /// What tests use, with a fake service.
    init(service: any RiotService, store: SnapshotStore) {
        self.service = service
        self.store = store
    }

    /// The saved snapshot for this player, with no network. Instant, so the
    /// app can show it before a refresh finishes.
    public func cachedSnapshot(for player: PlayerIdentity) -> LeagueSnapshot? {
        guard let snapshot = store.load(), snapshot.puuid == player.puuid else { return nil }
        return snapshot
    }

    /// Asks Riot what's new and returns an updated snapshot. If anything
    /// throws, the saved snapshot is left as it was.
    ///
    /// Logs one line per refresh with the number of requests it made, so
    /// Console.app shows a refresh with no new game costs exactly one.
    public func refresh(for player: PlayerIdentity) async throws -> LeagueSnapshot {
        let cached = cachedSnapshot(for: player)
        let counter = RequestCounter()
        do {
            let snapshot = try await RequestCounter.$current.withValue(counter) {
                try await fetchSnapshot(for: player, cached: cached)
            }
            if let cached {
                let newGames = snapshot.matchesNewer(than: cached).count
                Self.log.notice("Refresh: \(newGames) new, requests: \(counter.value)")
            } else {
                Self.log.notice("First load: \(snapshot.recentMatches.count) games, requests: \(counter.value)")
            }
            return snapshot
        } catch {
            Self.log.error("Refresh failed, requests: \(counter.value), error: \(String(describing: error), privacy: .public)")
            throw error
        }
    }

    /// Drops the newest game from the saved snapshot, so the next refresh
    /// finds it again as a new game. For the app's debug button: it shows a
    /// notification and a complication update without playing a match.
    /// Returns the shortened snapshot, or nil if there's nothing to drop.
    public func forgetNewestMatch(for player: PlayerIdentity) -> LeagueSnapshot? {
        guard let saved = cachedSnapshot(for: player), saved.recentMatches.count > 1 else { return nil }
        let older = LeagueSnapshot(
            puuid: saved.puuid,
            gameName: saved.gameName,
            tagLine: saved.tagLine,
            summonerLevel: saved.summonerLevel,
            profileIconID: saved.profileIconID,
            dataDragonVersion: saved.dataDragonVersion,
            recentMatches: Array(saved.recentMatches.dropFirst()),
            fetchedAt: saved.fetchedAt
        )
        try? store.save(older)
        return older
    }

    private func fetchSnapshot(
        for player: PlayerIdentity,
        cached: LeagueSnapshot?
    ) async throws -> LeagueSnapshot {
        let ids = try await service.matchIDs(puuid: player.puuid, count: Self.matchCount)

        // No new game since last time: one request and done. This is the
        // common case, and on a watch every request costs battery.
        if var unchanged = cached, unchanged.recentMatches.map(\.id) == ids {
            unchanged.fetchedAt = .now
            try? store.save(unchanged)
            return unchanged
        }

        // Something changed. The level and icon only change after games,
        // so they're fetched here, in parallel with everything below.
        async let summoner = service.summoner(puuid: player.puuid)

        let version = try await service.latestDataDragonVersion()
        let champions = try await service.champions(version: version)

        // Reuse what we have; download only games we've never seen.
        let known = Dictionary(
            uniqueKeysWithValues: (cached?.recentMatches ?? []).map { ($0.id, $0) }
        )
        let missing = ids.filter { known[$0] == nil }
        let downloaded = try await fetchMatches(missing, puuid: player.puuid, champions: champions)
        let all = known.merging(downloaded) { kept, _ in kept }

        let profile = try await summoner
        let snapshot = LeagueSnapshot(
            puuid: player.puuid,
            gameName: player.gameName,
            tagLine: player.tagLine,
            summonerLevel: profile.summonerLevel,
            profileIconID: profile.profileIconId,
            dataDragonVersion: version,
            // Riot's order (newest first). Games that fell off the end of
            // the 10 are dropped here.
            recentMatches: ids.compactMap { all[$0] },
            fetchedAt: .now
        )
        // A failed save only costs a re-download next launch.
        try? store.save(snapshot)
        return snapshot
    }

    /// Downloads several matches at once. If any fails, the whole group
    /// throws and the others are cancelled.
    private func fetchMatches(
        _ ids: [String],
        puuid: String,
        champions: [Int: Champion]
    ) async throws -> [String: MatchSummary] {
        let service = self.service
        return try await withThrowingTaskGroup(of: MatchSummary?.self) { group in
            for id in ids {
                group.addTask {
                    try await service.match(id: id).summary(for: puuid, champions: champions)
                }
            }
            var result: [String: MatchSummary] = [:]
            for try await summary in group {
                if let summary {
                    result[summary.id] = summary
                }
            }
            return result
        }
    }
}
