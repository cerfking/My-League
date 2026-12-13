import AlarmKit
import LeagueCore
import Observation
import SwiftUI
import os

@Observable @MainActor
final class SessionTimer {
    private let manager = AlarmManager.shared

    private(set) var authorizationState = AlarmManager.shared.authorizationState
    private(set) var currentAlarm: Alarm?
    private(set) var isStarting = false
    private(set) var lastError: LocalizedStringKey?

    var state: Alarm.State? { currentAlarm?.state }
    var isRunning: Bool { currentAlarm != nil }

    // Alarm has no metadata, so this is how we know which one is the session.
    private static let sessionIDKey = "SessionTimer.sessionID"

    private var savedSessionID: Alarm.ID? {
        get { UserDefaults.standard.string(forKey: Self.sessionIDKey).flatMap(UUID.init(uuidString:)) }
        set { UserDefaults.standard.set(newValue?.uuidString, forKey: Self.sessionIDKey) }
    }

    func watchAlarms() async {
        do {
            let alarms = try manager.alarms
            removeOrphans(from: alarms)
            apply(alarms, source: "launch")
        } catch {
            Logger.alarms.error("Couldn't read alarms: \(error)")
        }
        for await alarms in manager.alarmUpdates {
            apply(alarms, source: "update")
        }
    }

    func watchAuthorization() async {
        for await state in manager.authorizationUpdates {
            Logger.alarms.info("Authorization is now \(String(describing: state))")
            authorizationState = state
        }
    }

    // Alarms we can't match to the session can't be shown or stopped, so remove them.
    private func removeOrphans(from alarms: [Alarm]) {
        for alarm in alarms where alarm.id != savedSessionID {
            do {
                try manager.cancel(id: alarm.id)
                Logger.alarms.info("Cancelled orphaned alarm \(alarm.id) (\(String(describing: alarm.state)))")
            } catch {
                Logger.alarms.error("Couldn't cancel orphaned alarm \(alarm.id): \(error)")
            }
        }
    }

    private func apply(_ alarms: [Alarm], source: String) {
        let session = alarms.first { $0.id == savedSessionID }

        let old = currentAlarm.map { String(describing: $0.state) } ?? "none"
        let new = session.map { String(describing: $0.state) } ?? "none"
        if old != new {
            Logger.alarms.info("Session \(old) → \(new) (\(source), \(alarms.count) alarm(s) in total)")
        }

        if session == nil, savedSessionID != nil, source == "update" || currentAlarm == nil {
            savedSessionID = nil
        }
        currentAlarm = session
    }

    @discardableResult
    func start(duration: TimeInterval) async -> Bool {
        guard !isStarting, !isRunning else { return false }
        guard await ensureAuthorized() else { return false }
        isStarting = true
        lastError = nil
        defer { isStarting = false }

        let metadata = SessionTimerMetadata(startedAt: .now, plannedDuration: duration)
        // No stopButton since iOS 26.1; the system adds its own.
        let alert = AlarmPresentation.Alert(
            title: "Session over",
            secondaryButton: AlarmButton(text: "+15 min", textColor: .white, systemImageName: "plus"),
            secondaryButtonBehavior: .countdown
        )
        let countdown = AlarmPresentation.Countdown(
            title: "Playing",
            pauseButton: AlarmButton(text: "Pause", textColor: .orange, systemImageName: "pause.fill")
        )
        let paused = AlarmPresentation.Paused(
            title: "Paused",
            resumeButton: AlarmButton(text: "Resume", textColor: .orange, systemImageName: "play.fill")
        )
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert, countdown: countdown, paused: paused),
            metadata: metadata,
            tintColor: .orange
        )

        let id = UUID()
        let configuration = AlarmManager.AlarmConfiguration<SessionTimerMetadata>(
            countdownDuration: Alarm.CountdownDuration(preAlert: duration, postAlert: 15 * 60),
            attributes: attributes,
            stopIntent: StopSessionIntent(alarmID: id)
        )

        // Save first: the update can arrive before schedule returns.
        savedSessionID = id
        do {
            let alarm = try await manager.schedule(id: id, configuration: configuration)
            Logger.alarms.info("Scheduled session \(id) for \(duration) s, state \(String(describing: alarm.state))")
            return true
        } catch AlarmManager.AlarmError.maximumLimitReached {
            savedSessionID = nil
            lastError = "MyLeague has too many alarms. End one and try again."
            Logger.alarms.error("Couldn't schedule session: maximum number of alarms reached")
        } catch {
            savedSessionID = nil
            lastError = "Couldn't start the session. Try again."
            Logger.alarms.error("Couldn't schedule session: \(error)")
        }
        return false
    }

    func pause() { command("pause") { try manager.pause(id: $0) } }
    func resume() { command("resume") { try manager.resume(id: $0) } }
    func cancel() { command("cancel") { try manager.cancel(id: $0) } }
    func stop() { command("stop") { try manager.stop(id: $0) } }

    private func command(_ name: String, _ action: (Alarm.ID) throws -> Void) {
        guard let id = currentAlarm?.id else { return }
        do {
            try action(id)
            Logger.alarms.info("Sent \(name) for session \(id)")
        } catch {
            Logger.alarms.error("Couldn't \(name) session \(id): \(error)")
        }
    }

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
