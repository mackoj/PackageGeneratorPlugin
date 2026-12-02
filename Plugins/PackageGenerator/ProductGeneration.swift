import Foundation

// MARK: - Product rendering
//
// Kept free of `PackagePlugin` so the test target can compile this file directly.

/// Generates the products `package.products.append(contentsOf: [...])` section.
/// Includes all non-test, non-macro targets sorted alphabetically: `.executable` for an executable target, `.library` for the rest.
func generateProductsSection(
  parsedPackages: [ParsedPackage],
  config: ConfigurationV2
) -> String {
  let s1 = String(repeating: " ", count: config.spaces)

  let libs = parsedPackages
    .filter { !$0.isTest && !$0.isMacro }
    .sorted { $0.name < $1.name }

  var lines: [String] = []
  for lib in libs {
    // The product may be named differently from the target it wraps; `targets:` must
    // always reference the real target name.
    let productName = lib.productName ?? config.mappers.targets[lib.path, default: lib.name]
    if lib.isExecutable {
      lines.append("\(s1).executable(name: \"\(productName)\", targets: [\"\(lib.name)\"])")
      continue
    }
    let type = (lib.libraryType ?? config.libraryType).productArgument.map { "\($0), " } ?? ""
    lines.append("\(s1).library(name: \"\(productName)\", \(type)targets: [\"\(lib.name)\"])")
  }

  if lines.isEmpty {
    return "// MARK: - Targets\npackage.products.append(contentsOf: [\n])\n"
  }

  // Same text as appending "," to every line but the last, without the force unwrap or a copy per line.
  let body = lines.joined(separator: ",\n")
  return "// MARK: - Targets\npackage.products.append(contentsOf: [\n\(body)\n])\n\n"
}
