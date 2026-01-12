// swift-tools-version: 5.6
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Fetcher",
    platforms: [
        .iOS(.v13),
        .macOS(.v11)
    ],
    products: [
        // Products define the executables and libraries a package produces, and make them visible to other packages.
        .library(
            name: "Fetcher",
            targets: ["Fetcher"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/Snapp-Mobile/SwiftFormatLintPlugin.git",
            exact: "1.0.4"
        )
    ],
    targets: [
        // Targets are the basic building blocks of a package. A target can define a module or a test suite.
        // Targets can depend on other targets in this package, and on products in packages this package depends on.
        .target(
            name: "Fetcher",
            dependencies: [],
            resources: [
                .process("Mocks")
            ],
            plugins: [
                .plugin(name: "Lint", package: "SwiftFormatLintPlugin")
            ]
        ),
        .testTarget(
            name: "FetcherTests",
            dependencies: ["Fetcher"]),
    ]
)
