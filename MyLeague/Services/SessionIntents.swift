//
//  SessionIntents.swift
//  MyLeague
//
//  Created by Sebastian on 12/12/26.
//

import AlarmKit
import AppIntents
import Foundation
import os

/// Logger.alarms lives in the app target only, so the intents keep their own.
private let intentLog = Logger(subsystem: "cerf.MyLeague", category: "Intents")

enum SessionIntentError: Error {
    case badAlarmID(String)
}

private func parseAlarmID(from string: String) throws -> Alarm.ID {
    guard let id = UUID(uuidString: string) else { throw SessionIntentError.badAlarmID(string) }
    return id
}

/// Which process and bundle ran the intent.
private func logRun(_ name: String, _ id: String) {
    intentLog.info("""
        \(name, privacy: .public) for \(id, privacy: .public) \
        in process \(ProcessInfo.processInfo.processName, privacy: .public) \
        (\(Bundle.main.bundleIdentifier ?? "?", privacy: .public))
        """)
}

struct PauseSessionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Pause Session"
    static let isDiscoverable = false

    @Parameter(title: "Alarm ID") var alarmID: String

    init() {}
    init(alarmID: Alarm.ID) { self.alarmID = alarmID.uuidString }

    func perform() async throws -> some IntentResult {
        logRun("Pause", alarmID)
        try AlarmManager.shared.pause(id: parseAlarmID(from: alarmID))
        return .result()
    }
}

struct ResumeSessionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Resume Session"
    static let isDiscoverable = false

    @Parameter(title: "Alarm ID") var alarmID: String

    init() {}
    init(alarmID: Alarm.ID) { self.alarmID = alarmID.uuidString }

    func perform() async throws -> some IntentResult {
        logRun("Resume", alarmID)
        try AlarmManager.shared.resume(id: parseAlarmID(from: alarmID))
        return .result()
    }
}

/// "End" on the Live Activity: the session is still counting down, so remove it.
struct EndSessionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "End Session"
    static let isDiscoverable = false

    @Parameter(title: "Alarm ID") var alarmID: String

    init() {}
    init(alarmID: Alarm.ID) { self.alarmID = alarmID.uuidString }

    func perform() async throws -> some IntentResult {
        logRun("End", alarmID)
        try AlarmManager.shared.cancel(id: parseAlarmID(from: alarmID))
        return .result()
    }
}

/// Stop on the alert: the alarm is ringing, so silence it.
struct StopSessionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Stop Session Alarm"
    static let isDiscoverable = false

    @Parameter(title: "Alarm ID") var alarmID: String

    init() {}
    init(alarmID: Alarm.ID) { self.alarmID = alarmID.uuidString }

    func perform() async throws -> some IntentResult {
        logRun("Stop", alarmID)
        try AlarmManager.shared.stop(id: parseAlarmID(from: alarmID))
        // Phase 5 records the session's end here for the recap.
        return .result()
    }
}
