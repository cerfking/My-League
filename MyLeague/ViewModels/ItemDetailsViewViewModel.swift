//
//  ItemDetailsViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/17/24.
//

import Foundation
import Observation
import os
@Observable
class ItemDetailsViewViewModel {
    private let versionManager: VersionManager
    private let dataDragonService: DataDragonService
    
    var isLoading = false
    var errorMessage: String?

    let itemID: String
    var item: Item?
    init(itemID: String, versionManager: VersionManager, dataDragonService: DataDragonService = .shared) {
        self.itemID = itemID
        self.versionManager = versionManager
        self.dataDragonService = dataDragonService
      
    }
    func getItemFromId() async throws {
        

         let itemData = try await dataDragonService.getItems(
             version: versionManager.version,
             locale: "en_US"
         )

         let item = itemData.data[itemID]

         await MainActor.run {
             self.item = item
         }
           
     
    }
    
    @MainActor
    func loadItem() async {
        guard item == nil else { return }

        isLoading = true
        errorMessage = nil

        do {
            try await getItemFromId()
        } catch {
            errorMessage = "Failed to load item"
            Logger.data.error("Couldn't load the item: \(String(describing: error))")
        }

        isLoading = false
    }
}
