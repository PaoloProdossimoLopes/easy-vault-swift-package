// swift-tools-version: 6.4

import PackageDescription

let packageName = "EasyVault"
let packageImplementationName = "EasyKeychainVault"

let swiftSettings = [
    SwiftSetting.enableUpcomingFeature("ApproachableConcurrency")
]

let package = Package(
    name: packageName,
    platforms: [
        .iOS(.v15), .macOS(.v12), .tvOS(.v15), .watchOS(.v10), .visionOS(.v1)
    ],
    products: [
        .library(
            name: packageName,
            targets: [packageName]
        ),
        .library(
            name: packageImplementationName,
            targets: [packageImplementationName]
        ),
    ],
    targets: [
        .target(
            name: packageName,
            swiftSettings: swiftSettings
        ),
        
        .target(
            name: packageImplementationName,
            dependencies: [.target(name: packageName)],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "\(packageImplementationName)Tests",
            dependencies: [.target(name: packageImplementationName)],
            swiftSettings: swiftSettings
        ),
    ]
)
