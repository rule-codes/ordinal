// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ordinal",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Ordinal", targets: ["Ordinal"]),

        .library(name: "Ordinal Foundation Integration", targets: ["Ordinal Foundation Integration"]),
        .library(name: "Ordinal Test Support", targets: ["Ordinal Test Support"]),
    ],
    dependencies: [

        .package(
            url: "https://github.com/rule-codes/magnitude",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/carrier",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/difference",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/property",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/successor",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/predecessor",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/advancement",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/retreat",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/subtraction",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Ordinal",
            dependencies: [
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Advancement", package: "advancement"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Subtraction", package: "subtraction"),
                .product(name: "Predecessor", package: "predecessor"),
                .product(name: "Property", package: "property"),
                .product(name: "Retreat", package: "retreat"),
                .product(name: "Successor", package: "successor"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Sources/Ordinal"
        ),

        .target(
            name: "Ordinal Foundation Integration",
            dependencies: [
                .target(name: "Ordinal")
            ],
            path: "Sources/Ordinal Foundation Integration"
        ),
        .target(
            name: "Ordinal Test Support",
            dependencies: [
                .target(name: "Ordinal")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Ordinal Tests",
            dependencies: [
                .target(name: "Ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference"),
                .target(name: "Ordinal Test Support"),
                .target(name: "Ordinal Foundation Integration"),
            ],
            path: "Tests/Ordinal Tests"
        ),
        .testTarget(
            name: "Consolidated Ordinal Property Tests",
            dependencies: [

                .target(name: "Ordinal"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Property", package: "property"),
            ],
            path: "Tests/Consolidated swift-ordinal-property"
        ),
        .testTarget(
            name: "Ordinal Difference Carrier Migration Tests",
            dependencies: [
                .target(name: "Ordinal"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Ordinal Difference Carrier Migration Tests"
        ),
        .testTarget(
            name: "Ordinal Tagged Pointer Migration Tests",
            dependencies: [
                .target(name: "Ordinal"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Ordinal Tagged Pointer Migration Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .define("SYNCHRONIZATION_AVAILABLE", .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux, .windows])),
            .treatAllWarnings(as: .error),
        ]
}
