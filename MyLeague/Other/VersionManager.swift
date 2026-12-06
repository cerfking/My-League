//
//  File.swift
//  MyLeague
//
//  Created by Sebastian on 5/17/24.
//

import Foundation

import Combine

@MainActor
class VersionManager: ObservableObject {
    
    @Published var version: String = "16.9.1" // Default value
    private let dataDragonService: DataDragonService
    private var hasFetchedVersion = false
    
    init(dataDragonService: DataDragonService = .shared) {
        self.dataDragonService = dataDragonService
    }

    
    func fetchVersionIfNeeded() async throws {
      
        guard !hasFetchedVersion else { return }

        version = try await dataDragonService.getLatestVersion()
        hasFetchedVersion = true
        
    }
}

