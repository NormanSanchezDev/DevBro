//
//  TraceStep.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One moment of an execution: the line that runs, the values then and what happens.
public struct TraceStep: Hashable, Sendable, Decodable {
    /// The line of the code, starting at one.
    public let line: Int
    public let values: String
    public let note: String

    public init(line: Int, values: String, note: String) {
        self.line = line
        self.values = values
        self.note = note
    }
}
