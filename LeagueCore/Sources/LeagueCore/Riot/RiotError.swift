//
//  RiotError.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// Why a refresh failed. The app shows a short message for each case
/// and keeps showing the last snapshot.
public enum RiotError: Error, Equatable, Sendable {
    /// 401 or 403. Development keys expire every 24 hours.
    case keyRejected
    /// 404: wrong puuid or region.
    case notFound
    /// 429. `retryAfter` comes from Riot's Retry-After header.
    case rateLimited(retryAfter: Duration?)
    /// No connection, or the request timed out.
    case offline
    /// Any other status code.
    case badResponse(status: Int)
    /// Riot changed a field we rely on.
    case decodingFailed
}
