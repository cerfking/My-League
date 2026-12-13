//
//  SessionTimer.swift
//  MyLeague
//
//  Created by Sebastian on 12/12/26.
//

import AlarmKit
import LeagueCore
import Observation
import SwiftUI
import os

/// Starts and cancels play-session alarms through AlarmKit.
/// One instance for the whole app: the alarm outlives any single screen.
@Observable @MainActor
final class SessionTimer {
    private let manager = AlarmManager.shared

    private(set) var authorizationState = AlarmManager.shared.authorizationState
    /// The running session's alarm. Forgotten on relaunch until Phase 4.
    private(set) var currentAlarmID: Alarm.ID?
    private(set) var isStarting = false

    var isRunning: Bool { currentAlarmID != nil }

    func start(duration: TimeInterval) async {
        guard !isStarting, await ensureAuthorized() else { return }
        isStarting = true
        defer { isStarting = false }

        let metadata = SessionTimerMetadata(startedAt: .now, plannedDuration: duration)
        // iOS 26.1+ initializer: no stopButton, the system supplies Stop.
        let alert = AlarmPresentation.Alert(title: "Session over")
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert),
            metadata: metadata,
            tintColor: .orange
        )
        let configuration = AlarmManager.AlarmConfiguration<SessionTimerMetadata>
            .timer(duration: duration, attributes: attributes)

        let id = UUID()
        do {
            let alarm = try await manager.schedule(id: id, configuration: configuration)
            currentAlarmID = alarm.id
            Logger.alarms.info("Scheduled session \(id) for \(duration) s, state \(String(describing: alarm.state))")
        } catch {
            Logger.alarms.error("Couldn't schedule session: \(error)")
        }
    }

    func cancel() {
        guard let id = currentAlarmID else { return }
        do {
            try manager.cancel(id: id)
            Logger.alarms.info("Cancelled session \(id)")
        } catch {
            Logger.alarms.error("Couldn't cancel session \(id): \(error)")
        }
        currentAlarmID = nil
    }

    /// Asks only when the user actually tries to start a session.
    private func ensureAuthorized() async -> Bool {
        switch manager.authorizationState {
        case .authorized:
            authorizationState = .authorized
            return true
        case .denied:
            authorizationState = .denied
            return false
        case .notDetermined:
            do {
                authorizationState = try await manager.requestAuthorization()
            } catch {
                Logger.alarms.error("Authorization request failed: \(error)")
                return false
            }
            return authorizationState == .authorized
        @unknown default:
            return false
        }
    }
}
