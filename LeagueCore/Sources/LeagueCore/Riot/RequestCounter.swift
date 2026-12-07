//
//  RequestCounter.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import os

/// Counts the network requests one refresh makes, for the log line that
/// shows a refresh with no new game costs exactly one request.
///
/// It travels as a task-local value, so requests made from child tasks
/// (`async let`, task groups) are counted too, and two refreshes that
/// overlap keep separate counts.
final class RequestCounter: Sendable {
    @TaskLocal static var current: RequestCounter?

    private let count = OSAllocatedUnfairLock(initialState: 0)

    var value: Int { count.withLock { $0 } }

    func increment() {
        count.withLock { $0 += 1 }
    }
}
