//
//  RemoteImage.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// The URLSession every Data Dragon image loads through.
enum ImageLoading {
    /// The cache stores compressed bytes: a champion icon is about 28 KB and
    /// loading art about 58 KB, so 4 MB in memory covers every image on
    /// screen several times over. 32 MB on disk keeps them across launches.
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(
            memoryCapacity: 4 * 1024 * 1024,
            diskCapacity: 32 * 1024 * 1024
        )
        return URLSession(configuration: configuration)
    }()
}

extension EnvironmentValues {
    /// Which Data Dragon version image URLs use. RootView sets it from the snapshot.
    @Entry var dataDragon = DataDragon(version: "16.23.1")
}

/// AsyncImage with the app's cache policy in one place.
///
/// Data Dragon's CDN sends no Cache-Control header, so normal HTTP caching
/// would keep checking with the server. Its URLs are versioned and never
/// change, so `.returnCacheDataElseLoad` uses the cached copy whenever there is one.
///
/// In Always-On (wrist down) every image becomes its placeholder: bright
/// art costs power on a dimmed screen, and nobody's looking closely.
struct RemoteImage<Content: View, Placeholder: View>: View {
    let url: URL
    @ViewBuilder let content: (Image) -> Content
    @ViewBuilder let placeholder: () -> Placeholder

    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    var body: some View {
        if isLuminanceReduced {
            placeholder()
        } else {
            AsyncImage(
                request: URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 15)
            ) { image in
                content(image)
            } placeholder: {
                placeholder()
            }
        }
    }
}
