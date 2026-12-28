// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BopomofoCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "BopomofoCore",
            targets: ["BopomofoCore"]
        )
    ],
    targets: [
        .target(
            name: "BopomofoCore",
            path: "Sources/BopomofoCore"
        ),
        .testTarget(
            name: "BopomofoCoreTests",
            dependencies: ["BopomofoCore"],
            path: "Tests/BopomofoCoreTests"
        )
    ]
)
