import Foundation

// `Sendable` (SE-0302): a public value type is not inferred `Sendable`, so state it for use across isolation domains.
public struct ParsedPackage: Codable, CustomStringConvertible, Sendable {
  public var name: String
  public var isTest: Bool
  public var isMacro: Bool = false
  /// An `.executableTarget` with an `.executable` product: set by the plugin from config; not from CLI JSON.
  public var isExecutable: Bool = false
  public var dependencies: [String]
  public var path: String
  public var fullPath: String
  public var resources: String?
  public var exclude: [String] = []
  public var localDependencies: Int = 0
  public var hasBiggestNumberOfDependencies: Bool = false
  /// Extra target parameters (resources:, swiftSettings:, etc.) rendered verbatim after `path:`.
  public var parameters: [String]?
  /// Verbatim dependency strings injected into the `dependencies:` array as-is, bypassing import resolution.
  public var additionalDependencies: [String]?
  /// Linkage of the generated `.library` product; `nil` falls back to the global `libraryType`.
  public var libraryType: LibraryType?
  /// Name of the generated `.library` product when it must differ from the target name;
  /// `nil` falls back to `mappers.targets[path]`, then to the target name.
  public var productName: String?

  enum CodingKeys: String, CodingKey {
    case name
    case isTest
    case isMacro
    case dependencies
    case path
    case fullPath
    case resources
    case exclude
    case localDependencies
    case hasBiggestNumberOfDependencies
  }

  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.name = try container.decode(String.self, forKey: .name)
    self.isTest = try container.decode(Bool.self, forKey: .isTest)
    self.isMacro = try container.decodeIfPresent(Bool.self, forKey: .isMacro) ?? false
    self.dependencies = try container.decodeIfPresent([String].self, forKey: .dependencies) ?? []
    self.path = try container.decode(String.self, forKey: .path)
    self.fullPath = try container.decode(String.self, forKey: .fullPath)
    self.resources = try container.decodeIfPresent(String.self, forKey: .resources)
    self.exclude = try container.decodeIfPresent([String].self, forKey: .exclude) ?? []
    self.localDependencies = try container.decodeIfPresent(Int.self, forKey: .localDependencies) ?? 0
    self.hasBiggestNumberOfDependencies = try container.decodeIfPresent(Bool.self, forKey: .hasBiggestNumberOfDependencies) ?? false
    self.parameters = nil  // Set by plugin from config; not from CLI JSON
    self.additionalDependencies = nil  // Set by plugin from config; not from CLI JSON
    self.libraryType = nil  // Set by plugin from config; not from CLI JSON
    self.productName = nil  // Set by plugin from config; not from CLI JSON
  }

  public var hasResources: Bool {
    resources.map { !$0.isEmpty } ?? false
  }

  public var description: String {
    return "[\(dependencies.count)|\(localDependencies)] \(name) \(hasResources == false ? "" : "/ hasResources")"
  }
  
  public init(name: String, isTest: Bool, isMacro: Bool = false, isExecutable: Bool = false, dependencies: [String], path: String, fullPath: String, resources: String? = nil, localDependencies: Int = 0, hasBiggestNumberOfDependencies: Bool = false, exclude: [String] = [], parameters: [String]? = nil, additionalDependencies: [String]? = nil, libraryType: LibraryType? = nil, productName: String? = nil) {
    self.name = name
    self.isTest = isTest
    self.isMacro = isMacro
    self.isExecutable = isExecutable
    self.dependencies = dependencies
    self.path = path
    self.fullPath = fullPath
    self.resources = resources
    self.localDependencies = localDependencies
    self.hasBiggestNumberOfDependencies = hasBiggestNumberOfDependencies
    self.exclude = exclude
    self.parameters = parameters
    self.additionalDependencies = additionalDependencies
    self.libraryType = libraryType
    self.productName = productName
  }
}
