//
//  RiotDTOs.swift
//  LeagueCore
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

// Slim decoding models: only the fields the watch shows. JSONDecoder
// ignores every other key, so a full match response (~100 KB, 10 players)
// still decodes into these. Internal: nothing outside the package sees them.

struct SummonerDTO: Decodable, Sendable {
    let profileIconId: Int
    let summonerLevel: Int
}

struct MatchDTO: Decodable, Sendable {
    let metadata: Metadata
    let info: Info

    struct Metadata: Decodable, Sendable {
        let matchId: String
    }

    struct Info: Decodable, Sendable {
        /// Seconds.
        let gameDuration: Int
        /// Milliseconds since 1970.
        let gameEndTimestamp: Int64
        let gameMode: String
        let queueId: Int
        let participants: [Participant]
    }

    struct Participant: Decodable, Sendable {
        let puuid: String
        /// Matches the "key" field in Data Dragon's champion.json.
        let championId: Int
        /// Usually the Data Dragon key, but not always ("FiddleSticks").
        let championName: String
        let kills: Int
        let deaths: Int
        let assists: Int
        let win: Bool
        let totalMinionsKilled: Int
        let neutralMinionsKilled: Int
        let goldEarned: Int
        let item0: Int
        let item1: Int
        let item2: Int
        let item3: Int
        let item4: Int
        let item5: Int
        let item6: Int
    }
}

/// A champion's image key and display name, from Data Dragon.
struct Champion: Hashable, Sendable {
    /// "LeeSin": used in image URLs.
    let key: String
    /// "Lee Sin": shown to people.
    let name: String
}

/// Data Dragon's champion.json, keyed by champion name:
/// `{"data": {"LeeSin": {"id": "LeeSin", "key": "64", "name": "Lee Sin"}}}`
struct ChampionListDTO: Decodable, Sendable {
    let data: [String: Entry]

    struct Entry: Decodable, Sendable {
        let id: String
        /// The numeric champion ID, as a string.
        let key: String
        let name: String
    }

    /// Keyed by the numeric ID, which is what match responses carry.
    var byChampionID: [Int: Champion] {
        var result: [Int: Champion] = [:]
        for entry in data.values {
            if let id = Int(entry.key) {
                result[id] = Champion(key: entry.id, name: entry.name)
            }
        }
        return result
    }
}

extension MatchDTO {
    /// This game from one player's side, or nil if they weren't in it.
    func summary(for puuid: String, champions: [Int: Champion]) -> MatchSummary? {
        guard let player = info.participants.first(where: { $0.puuid == puuid }) else {
            return nil
        }
        // A champion newer than our Data Dragon version isn't in the list yet.
        let champion = champions[player.championId]
            ?? Champion(key: player.championName, name: player.championName)

        return MatchSummary(
            id: metadata.matchId,
            championKey: champion.key,
            championName: champion.name,
            kills: player.kills,
            deaths: player.deaths,
            assists: player.assists,
            didWin: player.win,
            gameMode: info.gameMode,
            queueName: QueueName.forID(info.queueId),
            creepScore: player.totalMinionsKilled + player.neutralMinionsKilled,
            goldEarned: player.goldEarned,
            items: [
                player.item0, player.item1, player.item2,
                player.item3, player.item4, player.item5,
                player.item6,
            ],
            duration: .seconds(info.gameDuration),
            endDate: Date(timeIntervalSince1970: TimeInterval(info.gameEndTimestamp) / 1000)
        )
    }
}

/// Riot's queue IDs, from https://static.developer.riotgames.com/docs/lol/queues.json
enum QueueName {
    static func forID(_ id: Int) -> String {
        switch id {
        case 0: "Custom"
        case 400: "Normal Draft"
        case 420: "Ranked Solo"
        case 430: "Normal Blind"
        case 440: "Ranked Flex"
        case 450: "ARAM"
        case 480: "Swiftplay"
        case 490: "Quickplay"
        case 700, 720: "Clash"
        case 900, 1010, 1900: "URF"
        case 1700, 1710: "Arena"
        case 2400: "ARAM Mayhem"
        default: "Other"
        }
    }
}
