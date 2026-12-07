//
//  Profile:ProfilePage.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// Page 1: the art of the champion you played most recently, with who you
/// are and how your last 10 games went in a compact block at the bottom,
/// so nothing sits on top of the art's focal point.
struct ProfilePage: View {
    let snapshot: LeagueSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Spacer(minLength: 0)
            ProfileHeader(
                gameName: snapshot.gameName,
                tagLine: snapshot.tagLine,
                level: snapshot.summonerLevel,
                iconID: snapshot.profileIconID
            )
            FormStrip(matches: snapshot.recentMatches)
            HStack {
                RecordSummary(
                    wins: snapshot.wins,
                    losses: snapshot.losses,
                    winRate: snapshot.winRate
                )
                Spacer(minLength: 4)
                if let streak = snapshot.streak, streak.length >= 2 {
                    StreakLabel(streak: streak)
                }
            }
        }
        // Keeps the block clear of the screen's rounded corners.
        .padding(.horizontal, 8)
        .containerBackground(for: .tabView) {
            if let newest = snapshot.recentMatches.first {
                ChampionArtBackground(
                    championKey: newest.championKey,
                    tint: .matchResult(won: newest.didWin),
                    style: .hero
                )
            }
        }
    }
}

/// Small icon beside the name and level, like a caption under the art.
struct ProfileHeader: View {
    let gameName: String
    let tagLine: String
    let level: Int
    let iconID: Int

    var body: some View {
        HStack(spacing: 6) {
            ProfileIcon(iconID: iconID)
                .frame(width: 34, height: 34)
            VStack(alignment: .leading, spacing: 0) {
                Text("\(gameName)\(Text("#\(tagLine)").foregroundStyle(.secondary))")
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text("Level \(level)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct RecordSummary: View {
    let wins: Int
    let losses: Int
    let winRate: Double

    var body: some View {
        Text("\(wins)W \(losses)L · \(winRate, format: .percent.precision(.fractionLength(0)))")
            .font(.footnote.monospacedDigit())
            .accessibilityLabel("\(wins) wins, \(losses) losses")
    }
}

/// Flame and a count for a win streak, a down arrow for a losing one.
/// VoiceOver gets the full sentence.
struct StreakLabel: View {
    let streak: Streak

    var body: some View {
        Label {
            Text("\(streak.length)")
        } icon: {
            Image(systemName: streak.isWinning ? "flame.fill" : "arrow.down.right")
                .foregroundStyle(streak.isWinning ? .orange : .red)
        }
        .font(.footnote.bold().monospacedDigit())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            streak.isWinning
                ? "\(streak.length)-game win streak"
                : "\(streak.length)-game losing streak"
        )
    }
}

#Preview("Winning") {
    TabView {
        ProfilePage(snapshot: .sample)
    }
    .tabViewStyle(.verticalPage)
}

#Preview("Losing") {
    TabView {
        ProfilePage(snapshot: .sampleLosing)
    }
    .tabViewStyle(.verticalPage)
}
