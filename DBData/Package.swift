// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DBData",
    platforms: [
        .iOS(.v27)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "DBData",
            targets: ["DBData"]
        ),
    ],
    dependencies: [
        .package(name: "DBDomain", path: "../DBDomain"),
        .package(name: "DBCore", path: "../DBCore"),
        .package(name: "DBShared", path: "../DBShared"),
        .package(url: "https://github.com/supabase/supabase-swift.git", exact: "2.55.7")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "DBData",
            dependencies: [
                .product(name: "DBDomain", package: "DBDomain"),
                .product(name: "DBCore", package: "DBCore"),
                .product(name: "Supabase", package: "supabase-swift"),
                .product(name: "DBShared", package: "DBShared")
            ],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "DBDataTests",
            dependencies: ["DBData"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
