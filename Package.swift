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
        .package(url: "https://github.com/rule-codes/addition", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/subtraction",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Ordinal",
            dependencies: [
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Addition", package: "addition"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Subtraction", package: "subtraction"),
                .product(name: "Property", package: "property"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Sources/Ordinal",
            swiftSettings: [
                .define(
                    "SYNCHRONIZATION_AVAILABLE",
                    .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux, .windows, .wasi])
                )
            ]
        ),
        .target(
            name: "Ordinal Test Support",
            dependencies: [
                .target(name: "Ordinal")
            ],
            path: "Tests/Support",
            swiftSettings: [
                .define(
                    "SYNCHRONIZATION_AVAILABLE",
                    .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux, .windows, .wasi])
                )
            ]
        ),
        .testTarget(
            name: "Ordinal Tests",
            dependencies: [
                .target(name: "Ordinal"),
                .target(name: "Ordinal Test Support"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            path: "Tests/Ordinal Tests"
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
