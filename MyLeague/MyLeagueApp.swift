//
//  MyLeagueApp.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/5.
//

import SwiftUI

@main
struct MyLeagueApp: App {
    @StateObject private var versionManager = VersionManager()
    
    @State private var sessionTimer = SessionTimer()
    
    init() {
        // Early, so the session is ready by the time you tap sign in.
        PhoneSessionManager.shared.activate()
    }
    
    var body: some Scene {
        WindowGroup {
            LoginView(viewModel: LoginViewViewModel(gameName:  AppGroupStorage.shared.gameName, tagLine:  AppGroupStorage.shared.tagLine))
                .task {
                    try? await versionManager.fetchVersionIfNeeded()
                }
                .task { await sessionTimer.watchAlarms() }
                .task { await sessionTimer.watchAuthorization() }

                .environmentObject(versionManager)
                .environment(sessionTimer)
                .asyncImageURLSession(ImageLoading.session)
        }
    }
}
