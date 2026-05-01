// swift-tools-version:6.1
import PackageDescription

let package = Package(
    name: "SnakeGame",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "SnakeGame", targets: ["SnakeGame"]),
    ],
    targets: [
        .target(
            name: "SnakeGame",
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        ),
    ]
)
