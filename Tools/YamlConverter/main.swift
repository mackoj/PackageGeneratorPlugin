import Foundation
import YAML

enum ConverterError: LocalizedError {
  case missingArgument(String)
  case unsupportedFormat(String)
  case invalidInput(String)

  var errorDescription: String? {
    switch self {
    case .missingArgument(let name):
      return "Missing required argument: \(name)"
    case .unsupportedFormat(let name):
      return "Unsupported format: \(name)"
    case .invalidInput(let message):
      return message
    }
  }
}

struct ConverterArguments {
  let inputFileURL: URL
  let outputFileURL: URL
  let inputFormat: String
  let outputFormat: String
}

do {
  let arguments = try parseArguments(CommandLine.arguments)
  let inputData = try Data(contentsOf: arguments.inputFileURL)
  let outputData: Data

  switch (arguments.inputFormat, arguments.outputFormat) {
  case ("json", "json"), ("yaml", "yaml"):
    outputData = inputData
  case ("json", "yaml"):
    let value = try JSONDecoder().decode(YAML.Value.self, from: inputData)
    outputData = Data(YAML.Emitter().emit(value).utf8)
  case ("yaml", "json"):
    guard let value = try YAML.Value.parseAll(bytes: Array(inputData)).first else {
      throw ConverterError.invalidInput("YAML input did not produce a value.")
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    outputData = try encoder.encode(value)
  default:
    throw ConverterError.unsupportedFormat("\(arguments.inputFormat) -> \(arguments.outputFormat)")
  }

  try outputData.write(to: arguments.outputFileURL, options: [.atomic])
} catch {
  FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
  exit(EXIT_FAILURE)
}

// Typed throws (SE-0413): argument parsing can only fail with `ConverterError`.
func parseArguments(_ arguments: [String]) throws(ConverterError) -> ConverterArguments {
  func value(after flag: String) throws(ConverterError) -> String {
    guard let index = arguments.firstIndex(of: flag), index < arguments.index(before: arguments.endIndex) else {
      throw ConverterError.missingArgument(flag)
    }
    return arguments[arguments.index(after: index)]
  }

  let inputFileURL = URL(fileURLWithPath: try value(after: "--input-file-url"))
  let outputFileURL = URL(fileURLWithPath: try value(after: "--output-file-url"))
  let inputFormat = try value(after: "--input-format").lowercased()
  let outputFormat = try value(after: "--output-format").lowercased()
  return ConverterArguments(
    inputFileURL: inputFileURL,
    outputFileURL: outputFileURL,
    inputFormat: inputFormat,
    outputFormat: outputFormat
  )
}
