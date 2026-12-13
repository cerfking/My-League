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

private let intentLog = Logger(subsystem: "cerf.MyLeague", category: "Intents")

enum SessionIntentError: Error {
    case badAlarmID(String)
}

private func parseAlarmID(from string: String) throws -> Alarm.ID {
    guard let id = UUID(uuidString: string) else { throw SessionIntentError.badAlarmID(string) }
    return id
}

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

struct StopSessionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Stop Session Alarm"
    static let isDiscoverable = false

    @Parameter(title: "Alarm ID") var alarmID: String

    init() {}
    init(alarmID: Alarm.ID) { self.alarmID = alarmID.uuidString }

    func perform() async throws -> some IntentResult {
        logRun("Stop", alarmID)
        try AlarmManager.shared.stop(id: parseAlarmID(from: alarmID))
        return .result()
    }
}
