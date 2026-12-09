// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "LeagueCore",
    platforms: [
        .watchOS(.v27),
        .iOS(.v27),
        // Only so `swift test` can run on the Mac.
        .macOS(.v15),
    ],
    products: [
        .library(
            name: "LeagueCore",
            targets: ["LeagueCore"]
        ),
    ],
    targets: [
        .target(
            name: "LeagueCore",
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "LeagueCoreTests",
            dependencies: ["LeagueCore"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
