//
//  SessionTimerMetadata.swift
//  LeagueCore
//
//  Created by Sebastian on 12/12/26.
//

#if canImport(AlarmKit)
import AlarmKit
import Foundation

/// Extra information attached to a session alarm.
/// It lives in LeagueCore so the app and the widget extension
/// both use exactly the same type.
public struct SessionTimerMetadata: AlarmMetadata {
    public var startedAt: Date
    public var plannedDuration: TimeInterval

    public init(startedAt: Date, plannedDuration: TimeInterval) {
        self.startedAt = startedAt
        self.plannedDuration = plannedDuration
    }
}
#endif
