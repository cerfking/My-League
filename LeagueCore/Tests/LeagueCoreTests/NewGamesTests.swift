//
//  NewGamesTests.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import Testing
@testable import LeagueCore

@Suite("New games and their notification")
struct NewGamesTests {
    // MARK: Which games are new

    @Test func twoNewerGamesAreNew() {
        // sampleLosing is sample with two newer games on top.
        let new = LeagueSnapshot.sampleLosing.matchesNewer(than: .sample)
        #expect(new.map(\.championKey) == ["Yasuo", "Zed"])
    }

    @Test func nothingNewWhenTheNewestGameIsTheSame() {
        #expect(LeagueSnapshot.sample.matchesNewer(than: .sample).isEmpty)
    }

    @Test func firstInstallAnnouncesNothing() {
        // No saved snapshot: these are old games, not news.
        #expect(LeagueSnapshot.sample.matchesNewer(than: nil).isEmpty)
    }

    @Test func anotherPlayersSnapshotAnnouncesNothing() {
        let someoneElse = LeagueSnapshot(
            puuid: "other-puuid", gameName: "Other", tagLine: "NA1",
            summonerLevel: 1, profileIconID: 1, dataDragonVersion: "16.23.1",
            recentMatches: [], fetchedAt: .now
        )
        #expect(LeagueSnapshot.sample.matchesNewer(than: someoneElse).isEmpty)
    }

    // MARK: What the notification says

    @Test func oneGame() throws {
        let ahri = LeagueSnapshot.sample.recentMatches[0]
        let alert = try #require(NewGamesAlert(newGames: [ahri]))
        #expect(alert.title == "Victory")
        #expect(alert.body == "Ahri 8/2/10 · 31 min")
        #expect(alert.id == ahri.id)
    }

    @Test func severalGamesMakeOneNotification() throws {
        let new = LeagueSnapshot.sampleLosing.matchesNewer(than: .sample)
        let alert = try #require(NewGamesAlert(newGames: new))
        #expect(alert.title == "2 new games: 0W 2L")
        #expect(alert.body == "Latest: Defeat · Yasuo 2/11/3 · 27 min")
        #expect(alert.id == new[0].id)
    }

    @Test func noGamesNoNotification() {
        #expect(NewGamesAlert(newGames: []) == nil)
    }

    // MARK: The debug button's path

    @Test func forgettingTheNewestGameMakesTheNextRefreshFindIt() async throws {
        let service = FakeRiotService(matchIDs: (1...12).reversed().map { "NA1_\($0)" })
        let repository = LeagueRepository(service: service, store: Fixtures.emptyStore())
        let loaded = try await repository.refresh(for: Fixtures.player)

        let older = try #require(await repository.forgetNewestMatch(for: Fixtures.player))
        #expect(older.recentMatches.first?.id == "NA1_11")
        let matchCallsBefore = await service.matchCalls

        let refreshed = try await repository.refresh(for: Fixtures.player)

        // Only the forgotten game is downloaded again, and it counts as new.
        #expect(await service.matchCalls - matchCallsBefore == 1)
        #expect(refreshed.matchesNewer(than: older).map(\.id) == ["NA1_12"])
        #expect(refreshed.recentMatches == loaded.recentMatches)
    }
}
