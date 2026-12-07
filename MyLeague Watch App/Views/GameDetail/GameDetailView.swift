//
//  GameDetailView.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// Pushed from the Recent page, over that champion's art.
struct GameDetailView: View {
    let match: MatchSummary

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                GameResultHeader(
                    didWin: match.didWin,
                    gameMode: match.gameMode,
                    queueName: match.queueName
                )
                KDABlock(
                    kills: match.kills,
                    deaths: match.deaths,
                    assists: match.assists,
                    ratio: match.kdaRatio
                )
                FarmAndGold(creepScore: match.creepScore, gold: match.goldEarned)
                ItemBuild(items: match.items)
                GameFacts(duration: match.duration, endDate: match.endDate)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(match.championName)
        .containerBackground(for: .navigation) {
            ChampionArtBackground(
                championKey: match.championKey,
                tint: .matchResult(won: match.didWin)
            )
        }
    }
}

struct GameResultHeader: View {
    let didWin: Bool
    let gameMode: String
    let queueName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(didWin ? "Victory" : "Defeat")
                .font(.title2.bold())
            Label {
                Text(queueName)
            } icon: {
                MapIcon(gameMode: gameMode)
                    .frame(width: 14, height: 14)
            }
            .font(.headline)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

struct KDABlock: View {
    let kills: Int
    let deaths: Int
    let assists: Int
    let ratio: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(kills) / \(deaths) / \(assists)")
                .font(.title3.monospacedDigit())
            Text("\(ratio, format: .number.precision(.fractionLength(1))) KDA")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(kills) kills, \(deaths) deaths, \(assists) assists")
    }
}

/// Creep score and gold, with the same icons as the iPhone match card.
struct FarmAndGold: View {
    let creepScore: Int
    let gold: Int

    var body: some View {
        HStack(spacing: 14) {
            Label {
                Text("\(creepScore)")
            } icon: {
                Image("minion").resizable().scaledToFit().frame(height: 14)
            }
            .accessibilityLabel("\(creepScore) minions")

            Label {
                Text(gold, format: .number.notation(.compactName).precision(.fractionLength(1)))
            } icon: {
                Image("gold").resizable().scaledToFit().frame(height: 14)
            }
            .accessibilityLabel("\(gold) gold")
        }
        .font(.footnote.monospacedDigit())
    }
}

/// Six items in a 3×2 grid like the iPhone card, with the trinket beside it.
struct ItemBuild: View {
    /// Seven slots; the last one is the trinket.
    let items: [Int]

    var body: some View {
        HStack(spacing: 8) {
            Grid(horizontalSpacing: 3, verticalSpacing: 3) {
                // The slot number is the identity here: slot 0 is always
                // slot 0, whatever item is in it.
                GridRow {
                    ForEach(0..<3, id: \.self) { slot in
                        ItemIcon(itemID: items[slot]).frame(width: 26, height: 26)
                    }
                }
                GridRow {
                    ForEach(3..<6, id: \.self) { slot in
                        ItemIcon(itemID: items[slot]).frame(width: 26, height: 26)
                    }
                }
            }
            ItemIcon(itemID: items[6])
                .frame(width: 26, height: 26)
                .clipShape(.circle)
        }
        .accessibilityHidden(true)
    }
}

struct GameFacts: View {
    let duration: Duration
    let endDate: Date

    var body: some View {
        VStack(spacing: 4) {
            LabeledContent("Length") {
                Text(duration, format: .time(pattern: .minuteSecond))
            }
            LabeledContent("Played") {
                Text(endDate, format: .relative(presentation: .named, unitsStyle: .abbreviated))
            }
        }
        .font(.footnote)
    }
}

#Preview("Win") {
    NavigationStack {
        GameDetailView(match: LeagueSnapshot.sample.recentMatches[0])
    }
}

#Preview("Loss") {
    NavigationStack {
        GameDetailView(match: LeagueSnapshot.sample.recentMatches[3])
    }
}
