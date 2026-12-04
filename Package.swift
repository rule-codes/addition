// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "addition",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Addition", targets: ["Addition"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/polarity", branch: "main")
    ],
    targets: [
        .target(
            name: "Addition",
            dependencies: [
                .product(name: "Polarity", package: "polarity")
            ],
            path: "Sources/Addition"
        ),
        .testTarget(
            name: "Addition Tests",
            dependencies: [
                .target(name: "Addition"),
                .product(name: "Polarity", package: "polarity"),
            ],
            path: "Tests/Addition Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
