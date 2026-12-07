// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "PackageGeneratorPlugin",
  platforms: [
    // swift-yaml (the YAML converter) uses `Span` and `InlineArray`, which ship in the macOS 26 standard library.
    .macOS(.v26),
  ],
  products: [
    .plugin(name: "PackageGenerator", targets: ["Package Generator"]),
  ],
  dependencies: [
    .package(url: "https://github.com/mackoj/swift-yaml.git", from: "1.0.0-rc.1"),
    // .package(path: "/Users/mac-JMACKO01/Developer/PackageGeneratorCLI"),
  ],
  targets: [
// The code that is used in the official version
   .binaryTarget(
     name: "package-generator-cli",
     url: "https://github.com/mackoj/PackageGeneratorCLI/releases/download/0.7.2/package-generator-cli-arm64-apple-macosx.artifactbundle.zip",
     checksum: "ad58ee6e61c2af07c563e76115c62de6659fcf63dd389db3fe90271f90905013"
   ),

// To test after building the artifact
//      .binaryTarget(
//        name: "package-generator-cli",
//        path: "../PackageGeneratorCLI/package-generator-cli-arm64-apple-macosx.artifactbundle.zip"
//      ),
    .executableTarget(
      name: "yaml-converter",
      dependencies: [
        .product(name: "YAML", package: "swift-yaml"),
      ],
      path: "Tools/YamlConverter",
      swiftSettings: strictSettings
    ),
    // `Target.plugin(...)` takes no `swiftSettings:`, so the plugin target gets only the Swift 6 language mode below.
    // Its PackagePlugin-free files are still checked with `strictSettings` through the test target and the benchmarks,
    // which compile them via the `Shared/` links.
    .plugin(
      name: "Package Generator",
      capability: .command(
        intent: .custom(
          verb: "package-generator",
          description: "Generate the Package.swift based on the packageGenerator config"
        ),
        permissions: [
          .writeToPackageDirectory(reason: "This plug-in need to update the Package.swift in the package folder."),
        ]
      ),
      dependencies: [
        .target(name: "package-generator-cli"),
        .target(name: "yaml-converter"),
      ],
      path: "Plugins/PackageGenerator"
    ),
    // A `.plugin` target cannot be imported, so this target compiles the
    // PackagePlugin-free generator sources directly (symlinked under `Shared/`).
    .testTarget(
      name: "PackageGeneratorTests",
      path: "Tests/PackageGeneratorTests",
      swiftSettings: strictSettings
    ),
  ],
  swiftLanguageModes: [.v6]
)

// Swift 6.2 settings (SE-0458 strict memory safety, SE-0335 ExistentialAny, SE-0409 InternalImportsByDefault,
// SE-0444 MemberImportVisibility, SE-0480 warning control), on every first-party target that accepts `swiftSettings`.
var strictSettings: [SwiftSetting] {
  [
    .strictMemorySafety(),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .treatAllWarnings(as: .error),
  ]
}
