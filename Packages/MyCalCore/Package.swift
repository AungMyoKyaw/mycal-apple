// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MyCalCore",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .watchOS(.v11)
    ],
    products: [
        .library(
            name: "MyCalCore",
            targets: ["MyCalCore"]
        )
    ],
    targets: [
        .target(
            name: "MyCalCore"
        ),
        .testTarget(
            name: "MyCalCoreTests",
            dependencies: ["MyCalCore"]
        )
    ]
)
