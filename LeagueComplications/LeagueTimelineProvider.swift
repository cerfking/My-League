//
//  LeagueTimelineProvider.swift
//  LeagueComplications
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import LeagueCore
import WidgetKit

/// What the complication shows at one moment. There's only ever one entry:
/// the app reloads the timeline when a new game arrives.
nonisolated struct LeagueEntry: TimelineEntry {
    let date: Date
    /// nil until the watch app has loaded games for someone.
    let snapshot: LeagueSnapshot?
}

/// Reads the snapshot the watch app saved, and never touches the network:
/// a provider gets very little time, and the app has already done the
/// fetching.
///
/// `nonisolated` opts out of the target's default main-actor isolation.
/// WidgetKit can call these from any thread (hence the `@Sendable`
/// completion handlers).
nonisolated struct LeagueTimelineProvider: TimelineProvider {
    /// Shown, redacted, while WidgetKit waits for the real entry.
    func placeholder(in context: Context) -> LeagueEntry {
        LeagueEntry(date: .now, snapshot: .sample)
    }

    /// A single entry for a quick look, such as the face editor's list.
    /// Sample data there if nothing's saved yet, so the choice isn't blank.
    func getSnapshot(in context: Context, completion: @escaping @Sendable (LeagueEntry) -> Void) {
        let saved = WatchShared.snapshotStore.load()
        completion(LeagueEntry(date: .now, snapshot: saved ?? (context.isPreview ? .sample : nil)))
    }

    /// One entry and `.never`. Nothing here goes stale on its own ("1 hour
    /// ago" updates itself), so the next reload comes from the app, when a
    /// new game arrives.
    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<LeagueEntry>) -> Void) {
        let entry = LeagueEntry(date: .now, snapshot: WatchShared.snapshotStore.load())
        completion(Timeline(entries: [entry], policy: .never))
    }
}
