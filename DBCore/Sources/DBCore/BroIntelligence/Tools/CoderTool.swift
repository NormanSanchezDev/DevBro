//
//  CodeTool.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import Foundation
import FoundationModels

/// A Foundation Models tool that frames a request for a code example.
///
/// The tool returns instructions for the model, not code. It isn't registered in the
/// standard catalog, so ``BroIntelligenceCore`` never calls it.
///
/// ## Example
///
/// ```swift
/// let session = LanguageModelSession(tools: [CoderTool()])
/// let response = try await session.respond(to: "Show a Swift view with a title.")
/// ```
public struct CoderTool: Tool {

    /// The name the model uses to call the tool.
    public let name = "coder"

    /// Tells the model when to call the tool.
    public let description = """
    Retrieves a programming code example for a specific language.
    Use this tool when the user requests a concrete code example.
    """
    
    /// Creates the tool.
    public init() {}

    /// The values the model generates when it calls the tool.
    @Generable
    public struct Arguments {

        @Guide(
            description: "Programming language for the requested code example."
        )
        var programmingLanguage: ProgrammingLanguage

        @Guide(
            description: "Description of the code example being requested."
        )
        var request: String
    }

    /// Builds the instructions for the requested example.
    ///
    /// - Parameter arguments: The programming language and the request.
    /// - Returns: Text that asks the model for an idiomatic example in that language.
    /// - Throws: Nothing. The `throws` comes from the `Tool` requirement.
    public func call(arguments: Arguments) async throws -> String {

        let language = arguments.programmingLanguage

        return """
        Programming language: \(language.displayName)
        Requested implementation: \(arguments.request)
        
        Generate an accurate, idiomatic code example.
        Use the programming language specified above.
        Result should be as:
            
        ```swift
        import SwiftUI
            
        public struct ExampleView: View {
            let title: String
            
            public init(_ title: String) {
                self.title = title
            }
            public var body: some View {
                VStack {
                    ...
                }
            }
        }
        ```
        Obviously, depends on `context` of the request.
        """
    }
}
