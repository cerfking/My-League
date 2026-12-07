//
//  WatchShared.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// What the watch app and its complications must agree on.
///
/// They run as separate processes, so they can't share memory. They share
/// a file in an App Group container, and the app asks WidgetKit to redraw
/// the complications by naming their widget kind. Both names live here so
/// the two targets can't drift apart.
public enum WatchShared {
    /// Must match the App Groups capability of both watch targets.
    /// The iPhone app's group is no help here: App Groups don't cross
    /// devices.
    public static let appGroupID = "group.cerf.MyLeague.watch"

    /// The complications' widget kind.
    public static let complicationKind = "LeagueComplications"

    /// The snapshot file both the app and its complications use.
    public static let snapshotStore = SnapshotStore(directory: containerDirectory)

    private static var containerDirectory: URL {
        guard let url = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        ) else {
            // A target is missing the App Groups capability. Stop here in
            // debug builds; release builds keep working, minus complications.
            assertionFailure("Add the \(appGroupID) App Group to this target")
            return .applicationSupportDirectory
        }
        return url
    }
}
