// swift-tools-version: 6.0

import PackageDescription

// Pacote apenas para a lógica que não depende do SDK do watchOS.
// HealthKit, WeatherKit, WatchKit e SwiftUI ficam de fora de propósito:
// eles só compilam no Xcode, no Mac.
// macOS 13 é o piso do `swift test`. watchOS 9 acompanha o app do SE 3.
let package = Package(
    name: "DevWatchCore",
    platforms: [
        .macOS(.v13),
        .watchOS(.v9)
    ],
    products: [
        .library(
            name: "DevWatchCore",
            targets: ["DevWatchCore"]
        )
    ],
    targets: [
        .target(
            name: "DevWatchCore",
            path: "DevWatchJSON",
            exclude: [
                "App",
                "Views",
                "Platform",
                "Resources",
                "Theme/DevWatchColors.swift",
                "Theme/DevWatchTypography.swift",
            ]
        ),
        .testTarget(
            name: "DevWatchCoreTests",
            dependencies: ["DevWatchCore"],
            path: "Tests"
        ),
    ]
)
