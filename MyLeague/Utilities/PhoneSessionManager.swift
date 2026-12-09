//
//  PhoneSessionManager.swift
//  MyLeague
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import LeagueCore
import WatchConnectivity
import os

/// Sends your Riot ID to the watch app after you sign in.
///
/// Uses the application context: the system keeps only the latest one and
/// delivers it whenever it can, even if the watch app isn't running. That's
/// right for "who's signed in", where only the newest value matters.
@MainActor
final class PhoneSessionManager: NSObject, WCSessionDelegate {
    static let shared = PhoneSessionManager()

    /// Kept so it can be sent again once the session is ready, or once the
    /// watch app gets installed.
    private var signedInPlayer: PlayerIdentity?

    /// Call once at launch.
    func activate() {
        // False on iPad, which can't pair with a watch.
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func send(_ account: AccountDto) {
        signedInPlayer = PlayerIdentity(
            gameName: account.gameName,
            tagLine: account.tagLine,
            puuid: account.puuid
        )
        sendIfPossible()
    }

    private func sendIfPossible() {
        guard let signedInPlayer, WCSession.isSupported() else { return }
        let session = WCSession.default
        // Each of these makes updateApplicationContext throw if false.
        guard session.activationState == .activated,
              session.isPaired,
              session.isWatchAppInstalled
        else { return }

        var context = signedInPlayer.applicationContext
        // The system silently skips a context identical to the last one it
        // sent, so a reinstalled watch app would never hear who's signed in.
        // A timestamp makes every send different. The watch ignores it.
        context["sentAt"] = Date.now
        do {
            try session.updateApplicationContext(context)
        } catch {
            Logger.watch.error("Couldn't send the Riot ID to the watch: \(String(describing: error))")
        }
    }

    // MARK: - WCSessionDelegate
    // Called on a background queue, so these are nonisolated and hop back
    // to the main actor before touching `signedInPlayer`.

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {
        // You may have signed in before activation finished.
        Task { @MainActor in self.sendIfPossible() }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        // Covers installing the watch app after signing in.
        Task { @MainActor in self.sendIfPossible() }
    }

    // Required on iOS, because an iPhone can switch between paired watches.
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        // Activate again to talk to the newly chosen watch.
        session.activate()
    }
}
