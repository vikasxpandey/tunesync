// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TuneSync",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "TuneSyncApp",
            targets: ["TuneSyncApp"]),
        .library(
            name: "TuneSync",
            targets: ["TuneSync"]),
    ],
    targets: [
        .target(
            name: "TuneSync"),
        .executableTarget(
            name: "TuneSyncApp",
            dependencies: ["TuneSync"])
    ]
)
