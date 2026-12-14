//
//  CodeExample.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A worked example: a mission, its code, why it behaves that way and how it runs.
public struct CodeExample: Hashable, Sendable, Decodable, Identifiable {
    public let id: String
    public let title: String
    public let mission: String
    public let code: String
    public let explanation: [String]
    public let trace: [TraceStep]

    public init(
        id: String,
        title: String,
        mission: String,
        code: String,
        explanation: [String],
        trace: [TraceStep] = []
    ) {
        self.id = id
        self.title = title
        self.mission = mission
        self.code = code
        self.explanation = explanation
        self.trace = trace
    }

    var isTraceable: Bool {
        let lines = code.split(separator: "\n", omittingEmptySubsequences: false).count
        return trace.allSatisfy { (1...lines).contains($0.line) }
    }
}
