// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StandByMusic",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .executable(name: "StandByMusic", targets: ["StandByMusic"])
    ],
    targets: [
        .executableTarget(
            name: "StandByMusic",
            path: "Sources"
        )
    ]
)
