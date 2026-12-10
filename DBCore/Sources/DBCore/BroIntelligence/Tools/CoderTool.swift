//
//  CodeTool.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import Foundation
import FoundationModels

struct CoderTool: Tool {

    let name = "code"

    let description = """
    Retrieves a programming code example for a specific language.
    Use this tool when the user requests a concrete code example.
    """

    @Generable
    struct Arguments {

        @Guide(
            description: "Programming language for the requested code example."
        )
        var programmingLanguage: ProgrammingLanguage

        @Guide(
            description: "Description of the code example being requested."
        )
        var request: String
    }

    func call(arguments: Arguments) async throws -> String {

        let language = arguments.programmingLanguage

        return """
        Programming language: \(language.displayName)
        Requested implementation: \(arguments.request)

        Generate an accurate, idiomatic code example.
        Use the programming language specified above.
        Explain the implementation when appropriate.
        """
    }
}
