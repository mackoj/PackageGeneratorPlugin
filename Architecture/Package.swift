// swift-tools-version: 6.2
import PackageDescription

// PackageGeneratorPlugin's mechanical rules (CODING_STANDARDS.md) as tests, written with swift-llm-check.
// A separate, test-only package, so the plugin never builds it and its dependencies stay swift-yaml alone.
// Run from the repository root: `swift test --package-path Architecture`.
let package = Package(
    name: "Architecture",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/mackoj/swift-llm-check.git", from: "0.5.0"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "601.0.0"..<"700.0.0"),
    ],
    targets: [
        .testTarget(
            name: "ArchitectureTests",
            dependencies: [
                .product(name: "LLMCheck", package: "swift-llm-check"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
            ],
            swiftSettings: strictSettings
        )
    ],
    swiftLanguageModes: [.v6]
)

// The root package's settings (see ../Package.swift): SE-0458, SE-0335, SE-0409, SE-0444, SE-0480.
var strictSettings: [SwiftSetting] {
    [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .treatAllWarnings(as: .error),
    ]
}
