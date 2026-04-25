// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HabitTracker",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "HabitTracker",
            targets: ["HabitTracker"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/eastriverlee/LLM.swift.git", from: "1.0.0")
    ],
    targets: [
        .target(
            name: "HabitTracker",
            dependencies: [
                .product(name: "LLM", package: "LLM.swift")
            ],
            path: "HabitTracker"
        ),
    ]
)
