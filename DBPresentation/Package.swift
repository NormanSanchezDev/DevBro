// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DBPresentation",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v27)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "DBPresentation",
            targets: ["DBPresentation"]
        ),
    ],
    dependencies: [
        .package(name: "DBDesignSystem", path: "../DBDesignSystem"),
        .package(name: "DBDomain", path: "../DBDomain"),
        .package(name: "DBShared", path: "../DBShared")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "DBPresentation",
            dependencies: [
                .product(name: "DBDesignSystem", package: "DBDesignSystem"),
                .product(name: "DBDomain", package: "DBDomain"),
                .product(name: "DBShared", package: "DBShared")
            ],
            resources: [
                .process("Resources")
            ],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ]
        ),
        .testTarget(
            name: "DBPresentationTests",
            dependencies: ["DBPresentation"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
