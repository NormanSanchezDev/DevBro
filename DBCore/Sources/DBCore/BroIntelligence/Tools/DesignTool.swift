//
//  DesignTool.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

public struct DesignTool: Tool {
    
    public let name: String = "design"
    public let description: String = "Generate the design for the database"
    
    public init() { }
    
    @Generable
    public struct DesignArguments {
        @Guide(description: "")
        var style: DesignStyle
    }
    
    @Generable
    public struct DesignOutput: Codable {
        public var designInstructions: String
    }
    
    public func call(arguments: DesignArguments) async throws -> String {
        let designStyle = arguments.style.rawValue
        return
            """
            Design guidelines: \(designStyle)
            
            Generate apropiatly the
            """
    }
    
}
