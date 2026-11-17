// swift-tools-version: 6.0

import PackageDescription

// Pacote apenas para a lógica que não depende do SDK do watchOS.
// HealthKit, WeatherKit, WatchKit e SwiftUI ficam de fora de propósito:
// eles só compilam no Xcode, no Mac.
let package = Package(
    name: "DevWatchCore",
    platforms: [
        .macOS(.v13),
        .watchOS(.v10)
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
