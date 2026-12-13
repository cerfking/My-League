//
//  SessionTimerMetadata.swift
//  LeagueCore
//
//  Created by Sebastian on 12/12/26.
//

#if canImport(AlarmKit)
import AlarmKit
import Foundation

public struct SessionTimerMetadata: AlarmMetadata {
    public var startedAt: Date
    public var plannedDuration: TimeInterval

    public init(startedAt: Date, plannedDuration: TimeInterval) {
        self.startedAt = startedAt
        self.plannedDuration = plannedDuration
    }
}
#endif
