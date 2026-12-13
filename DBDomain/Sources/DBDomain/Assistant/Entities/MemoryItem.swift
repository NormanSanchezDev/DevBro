//
//  MemoryItem.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Something the assistant remembers from one exchange: the fact, the concepts that link
/// it with other memories and its vector for semantic search.
public struct MemoryItem: Sendable, Equatable, Identifiable {
    public let id: UUID
    public let ownerID: UUID
    public let conversationID: UUID
    public let text: String
    public let concepts: [String]
    public let vector: [Float]?
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        ownerID: UUID,
        conversationID: UUID,
        text: String,
        concepts: [String],
        vector: [Float]?,
        createdAt: Date
    ) {
        self.id = id
        self.ownerID = ownerID
        self.conversationID = conversationID
        self.text = text
        self.concepts = concepts
        self.vector = vector
        self.createdAt = createdAt
    }
}
