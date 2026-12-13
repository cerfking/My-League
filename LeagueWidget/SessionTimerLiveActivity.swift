//
//  SessionTimerLiveActivity.swift
//  LeagueWidgetExtension
//
//  Created by Sebastian on 12/12/26.
//

import ActivityKit
import AlarmKit
import LeagueCore
import SwiftUI
import WidgetKit

struct SessionTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlarmAttributes<SessionTimerMetadata>.self) { context in
            SessionLockScreenView(context: context)
                .padding()
        } dynamicIsland: { context in
            let tint = context.attributes.tintColor
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("Session", systemImage: "gamecontroller.fill")
                        .foregroundStyle(tint)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    SessionTimeText(mode: context.state.mode)
                        .font(.title2.monospacedDigit().bold())
                }
                DynamicIslandExpandedRegion(.bottom) {
                    SessionProgress(mode: context.state.mode, tint: tint)
                    SessionControls(context: context)
                }
            } compactLeading: {
                Image(systemName: "gamecontroller.fill").foregroundStyle(tint)
            } compactTrailing: {
                SessionTimeText(mode: context.state.mode)
                    .monospacedDigit()
                    .frame(maxWidth: 56)
            } minimal: {
                Image(systemName: "timer").foregroundStyle(tint)
            }
            .keylineTint(tint)
        }
    }
}

// MARK: - Lock Screen

struct SessionLockScreenView: View {
    let context: ActivityViewContext<AlarmAttributes<SessionTimerMetadata>>

    var body: some View {
        let tint = context.attributes.tintColor
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label { Text(title) } icon: { Image(systemName: "gamecontroller.fill") }
                    .font(.headline)
                    .foregroundStyle(tint)
                Spacer()
                SessionTimeText(mode: context.state.mode)
                    .font(.title.monospacedDigit().bold())
            }
            SessionProgress(mode: context.state.mode, tint: tint)
            if let metadata = context.attributes.metadata {
                Text("Started \(metadata.startedAt, format: .dateTime.hour().minute())")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            SessionControls(context: context)
        }
    }

    /// The titles you set in Step 3, so the app and the activity can't disagree.
    private var title: LocalizedStringResource {
        let presentation = context.attributes.presentation
        switch context.state.mode {
        case .countdown: return presentation.countdown?.title ?? "Playing"
        case .paused: return presentation.paused?.title ?? "Paused"
        case .alert: return presentation.alert.title
        @unknown default: return "Session"
        }
    }
}

// MARK: - Shared pieces

struct SessionTimeText: View {
    let mode: AlarmPresentationState.Mode

    var body: some View {
        switch mode {
        case .countdown(let countdown):
            // The system counts this down without running your code every second.
            Text(timerInterval: countdown.startDate...countdown.fireDate, countsDown: true)
        case .paused(let paused):
            let remaining = paused.totalCountdownDuration - paused.previouslyElapsedDuration
            Text(Duration.seconds(remaining),
                 format: .time(pattern: remaining >= 3600 ? .hourMinuteSecond : .minuteSecond))
        case .alert:
            Text("Time's up")
        @unknown default:
            EmptyView()
        }
    }
}

struct SessionProgress: View {
    let mode: AlarmPresentationState.Mode
    let tint: Color

    var body: some View {
        switch mode {
        case .countdown(let countdown):
            // startDate is when the *current* run began (after the last resume).
            // Going back by the time already played makes the bar cover the whole session.
            let sessionStart = countdown.startDate.addingTimeInterval(-countdown.previouslyElapsedDuration)
            ProgressView(timerInterval: sessionStart...countdown.fireDate, countsDown: true) {
                EmptyView()
            } currentValueLabel: {
                EmptyView()
            }
            .tint(tint)
        case .paused(let paused):
            ProgressView(value: paused.totalCountdownDuration - paused.previouslyElapsedDuration,
                         total: paused.totalCountdownDuration)
                .tint(tint)
        default:
            EmptyView()
        }
    }
}

struct SessionControls: View {
    let context: ActivityViewContext<AlarmAttributes<SessionTimerMetadata>>

    var body: some View {
        let presentation = context.attributes.presentation
        let alarmID = context.state.alarmID

        HStack(spacing: 12) {
            switch context.state.mode {
            case .countdown:
                if let pause = presentation.countdown?.pauseButton {
                    Button(intent: PauseSessionIntent(alarmID: alarmID)) {
                        AlarmButtonLabel(button: pause)
                    }
                }
            case .paused:
                if let resume = presentation.paused?.resumeButton {
                    Button(intent: ResumeSessionIntent(alarmID: alarmID)) {
                        AlarmButtonLabel(button: resume)
                    }
                }
            default:
                EmptyView()
            }

            if case .alert = context.state.mode {
                // The system shows Stop on the alert itself.
            } else {
                Button(intent: EndSessionIntent(alarmID: alarmID)) {
                    Label("End", systemImage: "xmark")
                }
                .tint(.gray)
            }
        }
        .buttonStyle(.bordered)
        .tint(context.attributes.tintColor)
    }
}

struct AlarmButtonLabel: View {
    let button: AlarmButton

    var body: some View {
        Label {
            Text(button.text)
        } icon: {
            Image(systemName: button.systemImageName)
        }
        .foregroundStyle(button.textColor)
    }
}

extension AlarmAttributes where Metadata == SessionTimerMetadata {
    static var preview: AlarmAttributes<SessionTimerMetadata> {
        AlarmAttributes(
            presentation: AlarmPresentation(
                alert: .init(title: "Session over"),
                countdown: .init(title: "Playing"),
                paused: .init(title: "Paused",
                              resumeButton: AlarmButton(text: "Resume", textColor: .orange, systemImageName: "play.fill"))
            ),
            metadata: SessionTimerMetadata(startedAt: .now.addingTimeInterval(-600), plannedDuration: 3600),
            tintColor: .orange
        )
    }
}

extension AlarmPresentationState {
    static var previewCountdown: AlarmPresentationState {
        .init(alarmID: UUID(), mode: .countdown(.init(
            totalCountdownDuration: 3600, previouslyElapsedDuration: 0,
            startDate: .now.addingTimeInterval(-600), fireDate: .now.addingTimeInterval(3000))))
    }
    static var previewPaused: AlarmPresentationState {
        .init(alarmID: UUID(), mode: .paused(.init(totalCountdownDuration: 3600, previouslyElapsedDuration: 1500)))
    }
    static var previewAlert: AlarmPresentationState {
        .init(alarmID: UUID(), mode: .alert(.init(time: .init(hour: 21, minute: 30))))
    }
}

#Preview("Lock Screen", as: .content, using: AlarmAttributes<SessionTimerMetadata>.preview) {
    SessionTimerLiveActivity()
} contentStates: {
    AlarmPresentationState.previewCountdown
    AlarmPresentationState.previewPaused
    AlarmPresentationState.previewAlert
}

#Preview("Island expanded", as: .dynamicIsland(.expanded), using: AlarmAttributes<SessionTimerMetadata>.preview) {
    SessionTimerLiveActivity()
} contentStates: {
    AlarmPresentationState.previewCountdown
    AlarmPresentationState.previewPaused
}

#Preview("Island compact", as: .dynamicIsland(.compact), using: AlarmAttributes<SessionTimerMetadata>.preview) {
    SessionTimerLiveActivity()
} contentStates: {
    AlarmPresentationState.previewCountdown
}

#Preview("Island minimal", as: .dynamicIsland(.minimal), using: AlarmAttributes<SessionTimerMetadata>.preview) {
    SessionTimerLiveActivity()
} contentStates: {
    AlarmPresentationState.previewCountdown
}
