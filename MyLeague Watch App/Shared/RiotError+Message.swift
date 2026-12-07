//
//  RiotError+Message.swift
//  MyLeague
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

// The words live in the app, not the package: they're UI, and the app
// is where they get localized.
extension RiotError {
    /// Fits on one line at 40mm.
    var shortMessage: LocalizedStringResource {
        switch self {
        case .keyRejected: "API key expired"
        case .notFound: "Player not found"
        case .rateLimited: "Too many requests"
        case .offline: "Offline"
        case .badResponse: "Riot server error"
        case .decodingFailed: "Unexpected data"
        }
    }

    /// What to do about it, for the full-screen error.
    var hint: LocalizedStringResource {
        switch self {
        case .keyRejected: "Paste a new development key into Secrets.xcconfig and rebuild."
        case .notFound: "Check the puuid in AppConfiguration.swift."
        case .rateLimited: "Wait a minute, then try again."
        case .offline: "Connect to Wi-Fi or your iPhone, then try again."
        case .badResponse, .decodingFailed: "Try again later."
        }
    }
}
