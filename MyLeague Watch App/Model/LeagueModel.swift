//
//  LeagueModel.swift
//  MyLeague
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import LeagueCore

/// The app's one source of truth. Shows the saved snapshot right away,
/// then swaps in a fresh one when a refresh succeeds.
@MainActor
@Observable
final class LeagueModel {
    /// nil only before the first successful load ever.
    private(set) var snapshot: LeagueSnapshot?
    private(set) var isRefreshing = false
    /// Why the last refresh failed. `snapshot` keeps the previous data.
    private(set) var lastError: RiotError?

    private let repository: LeagueRepository
    private let player: PlayerIdentity

    init(repository: LeagueRepository, player: PlayerIdentity) {
        self.repository = repository
        self.player = player
    }

    /// Call once at launch.
    func start() async {
        // From disk, no network: the screen has games within milliseconds.
        snapshot = await repository.cachedSnapshot(for: player)
        await refresh()
    }

    func refresh() async {
        // A tap during the launch refresh shouldn't start a second one.
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            snapshot = try await repository.refresh(for: player)
            lastError = nil
        } catch let error as RiotError {
            lastError = error
        } catch {
            // CancellationError: whoever asked doesn't need the result.
        }
    }
}
