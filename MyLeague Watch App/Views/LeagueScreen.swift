//
//  LeagueScreen.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// Picks what to show: the games, a spinner on the very first load, or
/// an error if that first load failed. Once there's a snapshot, errors
/// never replace it; they're shown under the games instead.
struct LeagueScreen: View {
    let model: LeagueModel

    var body: some View {
        if model.player == nil {
            SignInOnPhoneView()
        } else if let snapshot = model.snapshot {
            RootView(
                snapshot: snapshot,
                isRefreshing: model.isRefreshing,
                lastError: model.lastError,
                onRefresh: refresh,
                onSimulateNewGame: simulateNewGame
            )
        } else if let error = model.lastError {
            FirstLoadFailedView(error: error, isRetrying: model.isRefreshing, onRetry: refresh)
        } else {
            ProgressView("Loading games…")
        }
    }

    private func refresh() {
        Task { await model.refresh() }
    }

    /// The debug button exists in debug builds only.
    private var simulateNewGame: (() -> Void)? {
        #if DEBUG
        return { Task { await model.simulateNewGame() } }
        #else
        return nil
        #endif
    }
}

/// Only shown when there's nothing saved to fall back on.
struct FirstLoadFailedView: View {
    let error: RiotError
    let isRetrying: Bool
    let onRetry: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "exclamationmark.icloud")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                Text(error.shortMessage)
                    .font(.headline)
                Text(error.hint)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button("Try Again", action: onRetry)
                    .disabled(isRetrying)
            }
        }
    }
}

/// Shown until the iPhone has sent a Riot ID.
struct SignInOnPhoneView: View {
    var body: some View {
        ContentUnavailableView {
            Label("Sign In on iPhone", systemImage: "iphone")
        } description: {
            Text("Open MyLeague on your iPhone and sign in. Your games will appear here.")
        }
    }
}

#Preview("Loaded") {
    RootView(snapshot: .sample)
}

#Preview("First load failed") {
    FirstLoadFailedView(error: .keyRejected, isRetrying: false) {}
}

#Preview("Loading") {
    ProgressView("Loading games…")
}

#Preview("Not signed in") {
    SignInOnPhoneView()
}

