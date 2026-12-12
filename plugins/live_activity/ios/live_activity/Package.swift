// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "live_activity",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "live-activity", targets: ["live_activity"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "live_activity",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
