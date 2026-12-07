//
//  GameNotifications.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import UserNotifications
import WatchKit

/// "Victory · Ahri 8/2/10 · 31 min" when a refresh finds a game you played.
enum GameNotifications {
    /// Asks once, after the first successful load rather than at launch:
    /// by then you've seen what the app does. Does nothing in the
    /// background, where the prompt can't appear, or once you've answered.
    static func requestPermissionIfNeeded() async {
        guard WKApplication.shared().applicationState == .active else { return }
        let center = UNUserNotificationCenter.current()
        guard await center.notificationSettings().authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.alert, .sound])
    }

    /// One notification for the newest game, mentioning any others.
    /// Without permission, the system quietly drops it.
    static func announce(_ newGames: [MatchSummary]) async {
        guard let alert = NewGamesAlert(newGames: newGames) else { return }
        let content = UNMutableNotificationContent()
        content.title = alert.title
        content.body = alert.body
        content.sound = .default
        // No trigger: deliver now.
        let request = UNNotificationRequest(identifier: alert.id, content: content, trigger: nil)
        try? await UNUserNotificationCenter.current().add(request)
    }
}

/// Decides what a notification does when it arrives while the app is open.
///
/// `nonisolated` like `WatchSessionManager`: the system calls it off the
/// main actor.
nonisolated final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate, Sendable {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        #if DEBUG
        // So the debug button can show the notification without leaving the app.
        [.banner, .list, .sound]
        #else
        // You're looking at the new game already: keep it in Notification
        // Center without a banner over it.
        [.list]
        #endif
    }
}
