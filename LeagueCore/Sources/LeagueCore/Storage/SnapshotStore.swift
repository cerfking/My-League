//
//  SnapshotStore.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// Saves and loads the snapshot as one JSON file.
///
/// The folder comes from outside: the app passes Application Support now,
/// and Phase 4 passes an App Group folder so the complications can read
/// the same file.
public struct SnapshotStore: Sendable {
    private let fileURL: URL

    public init(directory: URL) {
        fileURL = directory.appending(path: "snapshot.json")
    }

    /// nil if there's no file yet, or it's from an older format.
    /// Either way the next refresh rebuilds it.
    public func load() -> LeagueSnapshot? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(LeagueSnapshot.self, from: data)
    }

    /// `.atomic` writes to a temporary file and then swaps it in, so a
    /// reader never sees half a file, even if the app is killed mid-write.
    public func save(_ snapshot: LeagueSnapshot) throws {
        // Application Support doesn't exist until someone creates it.
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try JSONEncoder().encode(snapshot).write(to: fileURL, options: .atomic)
    }
}
