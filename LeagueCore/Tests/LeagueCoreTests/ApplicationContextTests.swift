//
//  ApplicationContextTests.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Testing
@testable import LeagueCore

@Suite("Riot ID sent from iPhone to watch")
struct ApplicationContextTests {
    @Test func survivesTheTrip() {
        let sent = PlayerIdentity(gameName: "RunningCoconut", tagLine: "NA1", puuid: "abc-123")
        #expect(PlayerIdentity(applicationContext: sent.applicationContext) == sent)
    }

    @Test func emptyContextMeansNotSignedIn() {
        // What `receivedApplicationContext` holds before the iPhone ever sent anything.
        #expect(PlayerIdentity(applicationContext: [:]) == nil)
    }

    @Test func missingOrEmptyPUUIDIsRejected() {
        #expect(PlayerIdentity(applicationContext: ["gameName": "A", "tagLine": "NA1"]) == nil)
        #expect(PlayerIdentity(applicationContext: ["gameName": "A", "tagLine": "NA1", "puuid": ""]) == nil)
    }

    @Test func wrongTypeIsRejected() {
        #expect(PlayerIdentity(applicationContext: ["gameName": "A", "tagLine": "NA1", "puuid": 42]) == nil)
    }
}
