//
//  DesignTool.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// A Foundation Models tool that returns the design guidelines to follow.
///
/// - Warning: The tool is unfinished: its ``description`` mentions a database and the
///   text it returns is cut off. It isn't registered in the standard catalog, so
///   ``BroIntelligenceCore`` never calls it.
///
/// ## Example
///
/// ```swift
/// let session = LanguageModelSession(tools: [DesignTool()])
/// let response = try await session.respond(to: "Design a settings screen.")
/// ```
public struct DesignTool: Tool {

    /// The name the model uses to call the tool.
    public let name: String = "design"
    /// Tells the model when to call the tool.
    public let description: String = "Generate the design for the database"

    /// Creates the tool.
    public init() { }

    /// The values the model generates when it calls the tool.
    @Generable
    public struct DesignArguments {
        @Guide(description: "")
        var style: DesignStyle
    }

    /// A structured form of the guidelines that ``call(arguments:)`` doesn't use yet.
    @Generable
    public struct DesignOutput: Codable {
        /// The guidelines as text.
        public var designInstructions: String
    }

    /// Builds the guidance for a design style.
    ///
    /// - Parameter arguments: The style chosen by the model.
    /// - Returns: Text that names the style.
    /// - Throws: Nothing. The `throws` comes from the `Tool` requirement.
    public func call(arguments: DesignArguments) async throws -> String {
        let designStyle = arguments.style.rawValue
        return
            """
            Design guidelines: \(designStyle)
            
            Generate apropiatly the
            """
    }
    
}
