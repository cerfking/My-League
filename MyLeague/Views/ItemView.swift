//
//  ItemView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/28.
//

import SwiftUI
import Kingfisher
struct ItemView: View {
    @EnvironmentObject var versionManager: VersionManager
    private let itemId: Int
    init(itemId: Int) {
        self.itemId = itemId
    }
    var body: some View {
        KFImage(URL(string: "https://ddragon.leagueoflegends.com/cdn/\(versionManager.version)/img/item/\(itemId).png"))
            .resizable()
            .scaledToFit()
            .aspectRatio(contentMode: .fit)
    }
}
//
//#Preview {
//    ItemView(itemId: 1001)
//        .environmentObject(VersionManager())
//}
