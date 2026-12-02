// swift-tools-version: 6.2
import PackageDescription

// PackageGeneratorPlugin's benchmarks, on ordo-one/package-benchmark (https://www.swift.org/blog/benchmarks/).
// A separate package so the plugin's dependencies stay swift-yaml alone. A `.plugin` target cannot be imported, so
// `GeneratorBenchmarks/Shared` links the plugin's PackagePlugin-free files, like the test target does.
// Run from the repository root: `swift package --package-path Benchmarks benchmark`.
let package = Package(
    name: "Benchmarks",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/ordo-one/package-benchmark.git", from: "1.38.0")
    ],
    targets: [
        .executableTarget(
            name: "GeneratorBenchmarks",
            dependencies: [
                .product(name: "Benchmark", package: "package-benchmark")
            ],
            path: "Benchmarks/GeneratorBenchmarks",
            swiftSettings: strictSettings,
            plugins: [
                .plugin(name: "BenchmarkPlugin", package: "package-benchmark")
            ]
        ),
        // Reads two `benchmark --format markdown` outputs and prints each benchmark's p50 before and after.
        .executableTarget(name: "p50", path: "Tools/P50", swiftSettings: strictSettings),
        // Reads an exported Time Profiler table and prints the hottest functions (scripts/profile.sh).
        .executableTarget(name: "hotspots", path: "Tools/Hotspots", swiftSettings: strictSettings),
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
