//
//  SessionTimerSheet.swift
//  MyLeague
//
//  Created by Sebastian on 12/12/26.
//

import AlarmKit
import SwiftUI

struct SessionTimerSheet: View {
    @Environment(SessionTimer.self) private var sessionTimer
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var isWaitingForSession = false

    private struct Preset: Identifiable {
        let id = UUID()
        let title: LocalizedStringKey
        let duration: TimeInterval
    }

    private var presets: [Preset] {
        var presets = [
            Preset(title: "30 minutes", duration: 30 * 60),
            Preset(title: "1 hour", duration: 60 * 60),
            Preset(title: "2 hours", duration: 2 * 60 * 60),
        ]
        #if DEBUG
        presets.insert(Preset(title: "15 seconds (debug)", duration: 15), at: 0)
        #endif
        return presets
    }

    var body: some View {
        NavigationStack {
            List {
                if sessionTimer.authorizationState == .denied {
                    Section {
                        Text("Alarms are turned off for MyLeague. Turn them on in Settings to use session timers.")
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                openURL(url)
                            }
                        }
                    }
                }

                Section("How long do you want to play?") {
                    ForEach(presets) { preset in
                        Button(preset.title) {
                            isWaitingForSession = true
                            Task {
                                // onChange closes the sheet once alarmUpdates reports the session.
                                if await !sessionTimer.start(duration: preset.duration) {
                                    isWaitingForSession = false
                                }
                            }
                        }
                    }
                }
                .disabled(sessionTimer.isRunning || sessionTimer.isStarting)

                if let state = sessionTimer.state {
                    Section("Current session") {
                        LabeledContent("Status") { Text(state.title) }

                        switch state {
                        case .countdown:
                            Button("Pause") { sessionTimer.pause() }
                        case .paused:
                            Button("Resume") { sessionTimer.resume() }
                        case .alerting:
                            Button("Stop") { sessionTimer.stop() }
                        default:
                            EmptyView()
                        }

                        if state != .alerting {
                            Button("End session", role: .destructive) { sessionTimer.cancel() }
                        }
                    }
                }

                if let lastError = sessionTimer.lastError {
                    Section {
                        Label(lastError, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Play session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
        .onChange(of: sessionTimer.isRunning) { _, isRunning in
            if isRunning, isWaitingForSession {
                isWaitingForSession = false
                dismiss()
            }
        }
    }
}

private extension Alarm.State {
    var title: LocalizedStringKey {
        switch self {
        case .scheduled: "Scheduled"
        case .countdown: "Playing"
        case .paused: "Paused"
        case .alerting: "Time's up"
        @unknown default: "Unknown"
        }
    }
}
