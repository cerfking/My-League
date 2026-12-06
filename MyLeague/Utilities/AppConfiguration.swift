//
//  AppConfiguration.swift
//  MyLeague
//
//  Created by Sebastian on 4/29/26.
//

import Foundation

enum AppConfiguration {
    static var riotAPIKey: String {
        Bundle.main.object(forInfoDictionaryKey: "RIOT_API_KEY") as? String ?? ""
    }
}
