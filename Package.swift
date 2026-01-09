// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Prevently",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "Prevently",
            targets: ["Prevently"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Prevently",
            dependencies: [],
            path: "Prevently",
            exclude: ["Resources/Info.plist"],
            resources: [
                .process("Resources/Assets.xcassets"),
                .process("Resources/Configuration")
            ]
        ),
        .testTarget(
            name: "PreventlyTests",
            dependencies: ["Prevently"],
            path: "PreventlyTests"
        ),
    ]
)
