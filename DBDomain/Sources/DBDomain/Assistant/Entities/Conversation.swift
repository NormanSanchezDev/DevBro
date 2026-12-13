//
//  Conversation.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// A saved session with the assistant. ``summary`` condenses its first
/// ``summarizedCount`` messages, which no longer travel complete to the model.
public struct Conversation: Sendable, Equatable, Identifiable {
    public let id: UUID
    public let ownerID: UUID
    public var title: String
    public let createdAt: Date
    public var updatedAt: Date
    public var summary: String?
    public var summarizedCount: Int

    public init(
        id: UUID = UUID(),
        ownerID: UUID,
        title: String,
        createdAt: Date,
        updatedAt: Date,
        summary: String? = nil,
        summarizedCount: Int = 0
    ) {
        self.id = id
        self.ownerID = ownerID
        self.title = title
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.summary = summary
        self.summarizedCount = summarizedCount
    }
}
