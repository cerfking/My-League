//
//  MatchArchive.swift
//  LeagueCore
//
//  Created by Sebastian on 12/8/26.
//

import Foundation
import os

/// Where matches come from: Riot, or a fake in tests.
protocol MatchSource: Sendable {
    func matchData(id: String) async throws -> Data
}

extension RiotAPI: MatchSource {}

/// Keeps every match it downloads on disk, so each one comes from Riot once.
///
/// A finished match never changes, so a saved copy is always good. Files
/// hold Riot's JSON as sent, one per match, and each caller decodes the
/// fields it needs. Pass a folder in Caches: the system may clear it when
/// space runs low, which only costs a download.
///
/// An actor, so two screens loading at once can't write the same file
/// together, and decoding runs off the main thread.
public actor MatchArchive {
    private let source: any MatchSource
    private let directory: URL
    private let maxConcurrentDownloads: Int
    private let maxStoredMatches: Int

    /// In Console.app, filter on subsystem `cerf.MyLeague`.
    private static let log = Logger(subsystem: "cerf.MyLeague", category: "Matches")

    /// - Parameters:
    ///   - maxConcurrentDownloads: Riot's development keys allow 20
    ///     requests a second, and other screens load at the same time.
    ///   - maxStoredMatches: About 100 KB each. The oldest downloads are
    ///     removed past this.
    public init(
        api: RiotAPI,
        directory: URL,
        maxConcurrentDownloads: Int = 4,
        maxStoredMatches: Int = 500
    ) {
        self.init(
            source: api,
            directory: directory,
            maxConcurrentDownloads: maxConcurrentDownloads,
            maxStoredMatches: maxStoredMatches
        )
    }

    /// What tests use, with a fake source.
    init(source: any MatchSource, directory: URL, maxConcurrentDownloads: Int = 4, maxStoredMatches: Int = 500) {
        self.source = source
        self.directory = directory
        self.maxConcurrentDownloads = max(1, maxConcurrentDownloads)
        self.maxStoredMatches = maxStoredMatches
    }

    /// The matches with these IDs, in the same order, decoded as `T`.
    ///
    /// Saved matches come from disk; the rest download a few at a time.
    /// A match that can't be loaded is left out, so a rate limit partway
    /// through still returns every match before it. Throws only when there
    /// were IDs and none of them could be loaded.
    public func matches<T: Decodable & Sendable>(_ ids: [String], as type: T.Type = T.self) async throws -> [T] {
        var loaded: [String: T] = [:]
        var missing: [String] = []
        for id in ids {
            guard let data = try? Data(contentsOf: fileURL(for: id)) else {
                missing.append(id)
                continue
            }
            // A saved match that doesn't decode is a model problem, not a
            // download problem, so downloading it again wouldn't help.
            if let match = decode(T.self, from: data, id: id) {
                loaded[id] = match
            }
        }
        let saved = loaded.count

        let (downloaded, failure) = await download(missing)
        if !downloaded.isEmpty {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        for (id, data) in downloaded {
            // A failed save only costs a download next time.
            try? data.write(to: fileURL(for: id), options: .atomic)
            if let match = decode(T.self, from: data, id: id) {
                loaded[id] = match
            }
        }
        if !downloaded.isEmpty {
            removeOldestBeyondLimit()
        }

        let notLoaded = missing.count - downloaded.count
        Self.log.notice("\(ids.count) matches: \(saved) saved, \(downloaded.count) downloaded, \(notLoaded) not loaded")
        if let failure, loaded.isEmpty, !ids.isEmpty {
            throw failure
        }
        return ids.compactMap { loaded[$0] }
    }

    // MARK: - Downloading

    /// Downloads up to `maxConcurrentDownloads` at once. A missing match is
    /// skipped; any other error (rate limit, expired key, offline) stops
    /// further downloads and is returned with whatever already arrived.
    private func download(_ ids: [String]) async -> (data: [String: Data], failure: (any Error)?) {
        guard !ids.isEmpty else { return ([:], nil) }
        let source = self.source
        let fetch: @Sendable (String) async -> (String, Result<Data, any Error>) = { id in
            do {
                return (id, .success(try await source.matchData(id: id)))
            } catch {
                return (id, .failure(error))
            }
        }

        var results: [String: Data] = [:]
        var failure: (any Error)?
        await withTaskGroup(of: (String, Result<Data, any Error>).self) { group in
            var waiting = ids[...]
            for _ in 0..<maxConcurrentDownloads {
                guard let id = waiting.popFirst() else { break }
                group.addTask { await fetch(id) }
            }
            for await (id, result) in group {
                switch result {
                case .success(let data):
                    results[id] = data
                case .failure(let error as RiotError) where error == .notFound:
                    Self.log.error("Match not found, skipped")
                case .failure(let error):
                    if failure == nil {
                        failure = error
                        Self.log.error("Downloads stopped: \(String(describing: error), privacy: .public)")
                    }
                }
                if failure == nil, let next = waiting.popFirst() {
                    group.addTask { await fetch(next) }
                }
            }
        }
        return (results, failure)
    }

    // MARK: - Files

    private func fileURL(for id: String) -> URL {
        directory.appending(path: "\(id).json")
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data, id: String) -> T? {
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            Self.log.error("Couldn't decode a match: \(String(describing: error), privacy: .public)")
            return nil
        }
    }

    /// Deletes the oldest downloads until at most `maxStoredMatches` remain.
    private func removeOldestBeyondLimit() {
        let fileManager = FileManager.default
        guard let files = try? fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.contentModificationDateKey]
        ), files.count > maxStoredMatches else { return }

        func savedDate(_ url: URL) -> Date {
            (try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
        }
        let oldestFirst = files.sorted { savedDate($0) < savedDate($1) }
        for file in oldestFirst.prefix(files.count - maxStoredMatches) {
            try? fileManager.removeItem(at: file)
        }
    }
}
