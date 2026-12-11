//
//  CodeTool.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import Foundation
import FoundationModels

public struct CoderTool: Tool {

    public let name = "coder"

    public let description = """
    Retrieves a programming code example for a specific language.
    Use this tool when the user requests a concrete code example.
    """
    
    public init() {}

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
