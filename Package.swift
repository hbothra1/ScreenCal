// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ScreenCal3",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "ScreenCal3",
            targets: ["ScreenCal3"]
        )
    ],
    targets: [
        .executableTarget(
            name: "ScreenCal3",
            path: "ScreenCal3",
            resources: [
                .process("Assets.xcassets")
            ]
        ),
        .testTarget(
            name: "ScreenCal3Tests",
            dependencies: ["ScreenCal3"],
            path: "Tests/ScreenCal3Tests"
        )
    ]
)
