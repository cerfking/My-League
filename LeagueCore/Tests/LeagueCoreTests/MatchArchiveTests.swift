//
//  MatchArchiveTests.swift
//  LeagueCore
//
//  Created by Sebastian on 12/8/26.
//

import Foundation
import Testing
@testable import LeagueCore

@Suite("Match archive")
struct MatchArchiveTests {
    let source = FakeMatchSource()
    /// A new, empty folder for each test.
    let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)
    /// Newest first, like Riot's list.
    let ids = (1...6).map { "NA1_\($0)" }

    func archive(maxConcurrentDownloads: Int = 4, maxStoredMatches: Int = 500) -> MatchArchive {
        MatchArchive(
            source: source,
            directory: directory,
            maxConcurrentDownloads: maxConcurrentDownloads,
            maxStoredMatches: maxStoredMatches
        )
    }

    @Test func firstLoadDownloadsEachMatchInOrder() async throws {
        let matches = try await archive().matches(ids, as: MatchDTO.self)

        #expect(matches.map(\.metadata.matchId) == ids)
        #expect(await source.calls == 6)
    }

    @Test func savedMatchesLoadWithNoRequests() async throws {
        _ = try await archive().matches(ids, as: MatchDTO.self)

        // A new archive on the same folder, like the next launch.
        let again = try await archive().matches(ids, as: MatchDTO.self)

        #expect(again.map(\.metadata.matchId) == ids)
        #expect(await source.calls == 6)
    }

    @Test func onlyNewMatchesDownload() async throws {
        _ = try await archive().matches(ids, as: MatchDTO.self)

        let matches = try await archive().matches(["NA1_7"] + ids, as: MatchDTO.self)

        #expect(matches.first?.metadata.matchId == "NA1_7")
        #expect(await source.calls == 7)
    }

    @Test func downloadsAFewAtATime() async throws {
        _ = try await archive(maxConcurrentDownloads: 3).matches(ids, as: MatchDTO.self)

        #expect(await source.mostAtOnce == 3)
    }

    @Test func rateLimitPartwayKeepsWhatArrived() async throws {
        await source.fail(after: 2, with: .rateLimited(retryAfter: nil))

        let matches = try await archive(maxConcurrentDownloads: 1).matches(ids, as: MatchDTO.self)

        #expect(matches.map(\.metadata.matchId) == ["NA1_1", "NA1_2"])
        // It stopped at the first refusal rather than trying the rest.
        #expect(await source.calls == 3)
    }

    @Test func throwsWhenNothingLoads() async {
        await source.fail(after: 0, with: .keyRejected)

        await #expect(throws: RiotError.keyRejected) {
            try await archive().matches(ids, as: MatchDTO.self)
        }
    }

    @Test func aMissingMatchIsSkipped() async throws {
        await source.remove("NA1_3")

        let matches = try await archive().matches(ids, as: MatchDTO.self)

        #expect(matches.map(\.metadata.matchId) == ids.filter { $0 != "NA1_3" })
    }

    @Test func oldestDownloadsAreRemovedPastTheLimit() async throws {
        _ = try await archive(maxStoredMatches: 4).matches(ids, as: MatchDTO.self)

        let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        #expect(files.count == 4)
    }
}

/// Serves `Fixtures.matchJSON` for any ID, counting calls and how many
/// run at once. An actor, because the archive calls it from several tasks.
actor FakeMatchSource: MatchSource {
    private(set) var calls = 0
    private(set) var mostAtOnce = 0
    private var running = 0
    /// Calls after this many succeed throw `failure`.
    private var failAfter: Int?
    private var failure = RiotError.offline
    private var missingIDs: Set<String> = []

    func fail(after count: Int, with error: RiotError) {
        failAfter = count
        failure = error
    }

    /// Makes this ID a 404.
    func remove(_ id: String) {
        missingIDs.insert(id)
    }

    func matchData(id: String) async throws -> Data {
        calls += 1
        let call = calls
        running += 1
        mostAtOnce = max(mostAtOnce, running)
        // Long enough for the other downloads to start meanwhile.
        try? await Task.sleep(for: .milliseconds(20))
        running -= 1

        if let failAfter, call > failAfter { throw failure }
        if missingIDs.contains(id) { throw RiotError.notFound }
        return Fixtures.matchJSON(id: id)
    }
}
