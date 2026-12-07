//
//  LeagueModel.swift
//  MyLeague
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import LeagueCore
import WidgetKit

/// The app's one source of truth. Shows the saved snapshot right away,
/// then swaps in a fresh one when a refresh succeeds.
@MainActor
@Observable
final class LeagueModel {
    /// Who's signed in. nil until the iPhone has sent a Riot ID.
    private(set) var player: PlayerIdentity?
    /// nil only before the first successful load for this player.
    private(set) var snapshot: LeagueSnapshot?
    private(set) var isRefreshing = false
    /// Why the last refresh failed. `snapshot` keeps the previous data.
    private(set) var lastError: RiotError?

    private let repository: LeagueRepository
    private let playerStore: PlayerStore

    init(repository: LeagueRepository, playerStore: PlayerStore = PlayerStore()) {
        self.repository = repository
        self.playerStore = playerStore
        player = playerStore.load()
    }

    /// Call once at launch. Does nothing until someone has signed in.
    func start() async {
        await refresh()
    }

    /// The iPhone sent a Riot ID: at sign-in, or the last one it sent,
    /// delivered again when this app's session activates.
    func signIn(as newPlayer: PlayerIdentity) async {
        // Usually the same person every launch: nothing to do.
        guard newPlayer != player else { return }
        player = newPlayer
        playerStore.save(newPlayer)
        // Never show the previous account's games under the new name.
        snapshot = nil
        lastError = nil
        await refresh()
    }

    /// The one refresh path. Launch, the refresh button, the debug button
    /// and the background task all come through here, so testing one tests
    /// them all.
    func refresh() async {
        // A tap during a refresh shouldn't start a second one.
        guard !isRefreshing else { return }
        isRefreshing = true
        defer {
            isRefreshing = false
            // Wherever the refresh came from, the next background one is
            // due 30 minutes after it.
            if player != nil {
                BackgroundRefresh.scheduleNext()
            }
        }

        // Goes round again only if you signed in as someone else while a
        // refresh was running: the old account's result is thrown away
        // and the new account is loaded.
        while let player {
            // A background launch skips start() and the UI, so load what's
            // saved first: it's what "new games" are measured against, and
            // the screen shows it while Riot is asked.
            if snapshot == nil {
                let cached = await repository.cachedSnapshot(for: player)
                // Every `await` is a point where a sign-in can slip in.
                guard player == self.player else { continue }
                snapshot = cached
            }
            do {
                let fresh = try await repository.refresh(for: player)
                if player == self.player {
                    await apply(fresh)
                }
            } catch let error as RiotError {
                if player == self.player {
                    lastError = error
                }
            } catch {
                // CancellationError: whoever asked doesn't need the result,
                // or the system ended a background run that took too long.
                return
            }
            if player == self.player { return }
        }
    }

    /// What a successful refresh changes, on screen and off it.
    private func apply(_ fresh: LeagueSnapshot) async {
        let newGames = fresh.matchesNewer(than: snapshot)
        // Redraw the complications only when there's something new to
        // show: every reload costs the watch energy.
        if fresh.newestMatchDiffers(from: snapshot) {
            WidgetCenter.shared.reloadTimelines(ofKind: WatchShared.complicationKind)
        }
        snapshot = fresh
        lastError = nil
        await GameNotifications.announce(newGames)
        await GameNotifications.requestPermissionIfNeeded()
    }

    #if DEBUG
    /// The debug button: forgets the newest saved game, then runs the same
    /// refresh a background task would. Riot still has that game, so the
    /// refresh finds it as new: a notification and a complication update,
    /// without playing a match.
    func simulateNewGame() async {
        guard let player, let older = await repository.forgetNewestMatch(for: player) else { return }
        guard player == self.player else { return }
        snapshot = older
        await refresh()
    }
    #endif
}
