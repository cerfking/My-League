//
//  DataDragon.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import Foundation

/// Builds Data Dragon image URLs for one game version.
public struct DataDragon: Hashable, Sendable {
    public let version: String

    public init(version: String) {
        self.version = version
    }

    private static let cdn = URL(string: "https://ddragon.leagueoflegends.com/cdn")!

    /// 300×300 PNG.
    public func profileIcon(_ id: Int) -> URL {
        Self.cdn.appending(path: "\(version)/img/profileicon/\(id).png")
    }

    /// 128×128 PNG.
    public func championIcon(_ key: String) -> URL {
        Self.cdn.appending(path: "\(version)/img/champion/\(key).png")
    }

    /// 64×64 PNG.
    public func itemIcon(_ id: Int) -> URL {
        Self.cdn.appending(path: "\(version)/img/item/\(id).png")
    }

    /// 308×560 JPEG of the default skin. Portrait like the watch screen,
    /// with about a quarter of the pixels of the 1215×717 splash art.
    public static func loadingArt(_ key: String) -> URL {
        cdn.appending(path: "img/champion/loading/\(key)_0.jpg")
    }
}
