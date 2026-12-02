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
        .library(name: "Addition", targets: ["Addition"]),

        .library(
            name: "Addition Foundation Integration",
            targets: ["Addition Foundation Integration"]
        ),
        .library(name: "Addition Test Support", targets: ["Addition Test Support"]),
        .library(name: "Advancement", targets: ["Advancement"]),
        .library(
            name: "Advancement Foundation Integration",
            targets: ["Advancement Foundation Integration"]
        ),
        .library(name: "Advancement Test Support", targets: ["Advancement Test Support"]),
        .library(name: "Successor", targets: ["Successor"]),
        .library(name: "Successor Foundation Integration", targets: ["Successor Foundation Integration"]),
        .library(name: "Successor Test Support", targets: ["Successor Test Support"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/polarity",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Addition",
            dependencies: [
                .product(name: "Polarity", package: "polarity")
            ],
            path: "Sources/Addition"
        ),

        .target(
            name: "Addition Foundation Integration",
            dependencies: [
                .target(name: "Addition")
            ],
            path: "Sources/Addition Foundation Integration"
        ),
        .target(
            name: "Addition Test Support",
            dependencies: [
                .target(name: "Addition")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Addition Tests",
            dependencies: [
                .target(name: "Addition"),
                .product(name: "Polarity", package: "polarity"),
                .target(name: "Addition Test Support"),
            ],
            path: "Tests/Addition Tests"
        ),
        .target(
            name: "Advancement",
            dependencies: [
                .target(name: "Addition")
            ],
            path: "Sources/Advancement"
        ),
        .target(
            name: "Advancement Foundation Integration",
            dependencies: [
                .target(name: "Advancement")
            ],
            path: "Sources/Advancement Foundation Integration"
        ),
        .target(
            name: "Advancement Test Support",
            dependencies: [
                .target(name: "Advancement")
            ],
            path: "Tests/Advancement Support"
        ),
        .testTarget(
            name: "Advancement Tests",
            dependencies: [
                .target(name: "Advancement"),
                .target(name: "Addition"),
                .target(name: "Advancement Test Support"),
            ],
            path: "Tests/Advancement Tests"
        ),
        .target(
            name: "Successor",
            dependencies: [
                .target(name: "Addition")
            ],
            path: "Sources/Successor"
        ),
        .target(
            name: "Successor Foundation Integration",
            dependencies: [
                .target(name: "Successor")
            ],
            path: "Sources/Successor Foundation Integration"
        ),
        .target(
            name: "Successor Test Support",
            dependencies: [
                .target(name: "Successor")
            ],
            path: "Tests/Successor Support"
        ),
        .testTarget(
            name: "Successor Tests",
            dependencies: [
                .target(name: "Successor"),
                .target(name: "Addition"),
                .target(name: "Successor Test Support"),
            ],
            path: "Tests/Successor Tests"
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
