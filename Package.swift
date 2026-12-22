// swift-tools-version: 6.4

import PackageDescription

let packageName = "EasyVault"

let swiftSettings = [
    SwiftSetting.enableUpcomingFeature("ApproachableConcurrency")
]

let package = Package(
    name: packageName,
    products: [
        .library(
            name: packageName,
            targets: [packageName]
        ),
    ],
    targets: [
        .target(
            name: packageName,
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "\(packageName)Tests",
            dependencies: [packageName],
            swiftSettings: swiftSettings
        ),
    ]
)
