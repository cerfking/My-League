//
//  RemoteImage.swift
//  MyLeague
//
//  Replaces Kingfisher's KFImage for Data Dragon art and mastery crests.
//

import SwiftUI

/// The URLSession every remote image loads through. MyLeagueApp applies it
/// with `asyncImageURLSession(_:)`.
enum ImageLoading {
    /// The cache stores compressed bytes: splash art is about 140 KB and
    /// an icon 6 to 30 KB, so 16 MB in memory covers every screen several
    /// times over. 100 MB on disk keeps them across launches.
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(
            memoryCapacity: 16 * 1024 * 1024,
            diskCapacity: 100 * 1024 * 1024
        )
        return URLSession(configuration: configuration)
    }()
}

/// `AsyncImage` with the app's cache policy, empty and clear until the image
/// loads (as KFImage was).
///
/// Data Dragon's CDN sends no Cache-Control header, so normal HTTP caching
/// would keep checking with the server. Its image URLs don't change, so
/// `.returnCacheDataElseLoad` uses the cached copy whenever there is one
/// (the watch app does the same).
///
/// Use it like an `Image`: `RemoteImage(url).resizable().scaledToFit()`.
struct RemoteImage: View {
    private let url: URL?
    private var isResizable = false

    init(_ url: URL?) {
        self.url = url
    }

    /// Makes the image resizable, like `Image.resizable()`.
    func resizable() -> RemoteImage {
        var copy = self
        copy.isResizable = true
        return copy
    }

    var body: some View {
        if let url {
            AsyncImage(
                request: URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 15)
            ) { image in
                if isResizable {
                    image.resizable()
                } else {
                    image
                }
            } placeholder: {
                Color.clear
            }
        } else {
            Color.clear
        }
    }
}
