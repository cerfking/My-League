//
//  Untitled.swift
//  MyLeague
//
//  Created by Sebastian on 4/29/26.
//
import Foundation
final class AppGroupStorage {
    static let shared = AppGroupStorage()

    private let defaults = UserDefaults(suiteName: "group.cerf.MyLeague.LeagueWidget")

    private init() {}

    var gameName: String {
        get { defaults?.string(forKey: "GameName") ?? "" }
        set { defaults?.set(newValue, forKey: "GameName") }
    }

    var tagLine: String {
        get { defaults?.string(forKey: "TagLine") ?? "" }
        set { defaults?.set(newValue, forKey: "TagLine") }
    }

    var puuid: String {
        get { defaults?.string(forKey: "PUUID") ?? "" }
        set { defaults?.set(newValue, forKey: "PUUID") }
    }

    var summonerLevel: String {
        get { defaults?.string(forKey: "SummonerLevel") ?? "" }
        set { defaults?.set(newValue, forKey: "SummonerLevel") }
    }

    var summonerProfileIconURL: String {
        get { defaults?.string(forKey: "SummonerProfileIconURL") ?? "" }
        set { defaults?.set(newValue, forKey: "SummonerProfileIconURL") }
    }

    var topChampionImageURL: String {
        get { defaults?.string(forKey: "TopChampionImageURL") ?? "" }
        set { defaults?.set(newValue, forKey: "TopChampionImageURL") }
    }
}
