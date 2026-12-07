//
//  LeagueRepositoryTests.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Testing
@testable import LeagueCore

@Suite("Repository")
struct LeagueRepositoryTests {
    /// 12 games on the server, newest first: NA1_12 ... NA1_1.
    let service = FakeRiotService(matchIDs: (1...12).reversed().map { "NA1_\($0)" })
    let store = Fixtures.emptyStore()

    var repository: LeagueRepository {
        LeagueRepository(service: service, store: store)
    }

    @Test func firstLaunchFetchesTenMatches() async throws {
        let snapshot = try await repository.refresh(for: Fixtures.player)

        #expect(snapshot.recentMatches.count == 10)
        #expect(snapshot.recentMatches.first?.id == "NA1_12")
        #expect(snapshot.dataDragonVersion == "16.23.1")
        #expect(await service.matchCalls == 10)
        // And it was saved.
        #expect(store.load() == snapshot)
    }

    @Test func refreshWithNoNewGameMakesExactlyOneRequest() async throws {
        let first = try await repository.refresh(for: Fixtures.player)
        let callsBefore = await service.totalCalls

        let second = try await repository.refresh(for: Fixtures.player)

        #expect(await service.totalCalls - callsBefore == 1)
        #expect(second.recentMatches == first.recentMatches)
        #expect(second.fetchedAt >= first.fetchedAt)
    }

    @Test func oneNewGameDownloadsOnlyThatGame() async throws {
        _ = try await repository.refresh(for: Fixtures.player)
        let matchCallsBefore = await service.matchCalls
        await service.playNewGame(id: "NA1_13")

        let snapshot = try await repository.refresh(for: Fixtures.player)

        #expect(await service.matchCalls - matchCallsBefore == 1)
        #expect(snapshot.recentMatches.first?.id == "NA1_13")
        // Still 10: the oldest one fell off.
        #expect(snapshot.recentMatches.count == 10)
        #expect(!snapshot.recentMatches.contains { $0.id == "NA1_3" })
    }

    @Test func rateLimitLeavesTheSavedSnapshotAlone() async throws {
        let saved = try await repository.refresh(for: Fixtures.player)
        await service.playNewGame(id: "NA1_13")
        await service.fail(with: .rateLimited(retryAfter: .seconds(10)))

        await #expect(throws: RiotError.rateLimited(retryAfter: .seconds(10))) {
            try await repository.refresh(for: Fixtures.player)
        }
        #expect(store.load() == saved)
    }

    @Test func savedSnapshotIsIgnoredForAnotherPlayer() async throws {
        _ = try await repository.refresh(for: Fixtures.player)
        let someoneElse = PlayerIdentity(gameName: "Other", tagLine: "NA1", puuid: "other-puuid")

        #expect(await repository.cachedSnapshot(for: someoneElse) == nil)
        #expect(await repository.cachedSnapshot(for: Fixtures.player) != nil)
    }
}
