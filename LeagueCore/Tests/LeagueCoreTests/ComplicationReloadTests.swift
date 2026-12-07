//
//  ComplicationReloadTests.swift
//  LeagueCoreTests
//
//  Created by Sebastian on 12/6/26.
//

import Foundation
import Testing
@testable import LeagueCore

@Suite("When the complications need redrawing")
struct ComplicationReloadTests {
    @Test func sameNewestGameMeansNoReload() {
        var refreshed = LeagueSnapshot.sample
        // An unchanged refresh only moves fetchedAt forward.
        refreshed.fetchedAt = .now.addingTimeInterval(60)
        #expect(!refreshed.newestMatchDiffers(from: .sample))
    }

    @Test func newGameMeansReload() {
        // sampleLosing is sample with two newer games on top.
        #expect(LeagueSnapshot.sampleLosing.newestMatchDiffers(from: .sample))
    }

    @Test func firstLoadMeansReload() {
        // Nothing saved yet, so the complications show the "no games" state.
        #expect(LeagueSnapshot.sample.newestMatchDiffers(from: nil))
    }
}
