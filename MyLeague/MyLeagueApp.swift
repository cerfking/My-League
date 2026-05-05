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
    
    var body: some Scene {
        WindowGroup {
            LoginView(viewModel: LoginViewViewModel(gameName:  AppGroupStorage.shared.gameName, tagLine:  AppGroupStorage.shared.tagLine))
                .task {
                    try? await versionManager.fetchVersionIfNeeded()
                    
                }
               
                .environmentObject(versionManager)
        }
    }
}
