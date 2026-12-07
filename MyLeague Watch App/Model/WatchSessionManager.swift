//
//  WatchSessionManager.swift
//  MyLeague
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import LeagueCore
import WatchConnectivity

/// Receives your Riot ID from the iPhone and hands it out as an async stream.
///
/// `nonisolated` opts this class out of the target's default main-actor
/// isolation: WatchConnectivity calls the delegate methods on a background
/// queue. The stream's continuation is safe to use from any thread, and
/// whoever reads `players` decides which actor handles them.
nonisolated final class WatchSessionManager: NSObject, WCSessionDelegate, Sendable {
    /// Every Riot ID the iPhone sends, starting with the last one it sent
    /// before this launch.
    let players: AsyncStream<PlayerIdentity>
    private let continuation: AsyncStream<PlayerIdentity>.Continuation

    override init() {
        // Only the newest matters if several arrive before anyone reads.
        (players, continuation) = AsyncStream.makeStream(bufferingPolicy: .bufferingNewest(1))
        super.init()
    }

    /// Call once, as early as possible.
    func activate() {
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {
        // A context sent while this app wasn't running waits here; there's
        // no didReceive call for it.
        receive(session.receivedApplicationContext)
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        receive(applicationContext)
    }

    private func receive(_ context: [String: Any]) {
        guard let player = PlayerIdentity(applicationContext: context) else { return }
        continuation.yield(player)
    }
}
