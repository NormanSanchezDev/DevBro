//
//  MemoryDraft.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// The fact and concepts extracted from an exchange, before they are indexed.
public struct MemoryDraft: Sendable, Equatable {
    public let text: String
    public let concepts: [String]

    public init(text: String, concepts: [String]) {
        self.text = text
        self.concepts = concepts
    }
}
