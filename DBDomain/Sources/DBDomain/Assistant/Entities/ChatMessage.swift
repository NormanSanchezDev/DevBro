//
//  ChatMessage.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// One message of a conversation.
public struct ChatMessage: Sendable, Equatable, Identifiable {
    public enum Role: String, Sendable {
        case user
        case assistant
    }

    public let id: UUID
    public let conversationID: UUID
    public let role: Role
    public let text: String
    public let createdAt: Date

    public init(id: UUID = UUID(), conversationID: UUID, role: Role, text: String, createdAt: Date) {
        self.id = id
        self.conversationID = conversationID
        self.role = role
        self.text = text
        self.createdAt = createdAt
    }
}
