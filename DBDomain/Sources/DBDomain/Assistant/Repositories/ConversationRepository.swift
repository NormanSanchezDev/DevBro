//
//  ConversationRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Storage of conversations and their messages.
public protocol ConversationRepository: Sendable {
    /// The conversations of an account, the most recently used first.
    func conversations(ownerID: UUID) async throws -> [Conversation]
    /// The messages of a conversation, the oldest first.
    func messages(conversationID: UUID) async throws -> [ChatMessage]
    /// Inserts or updates a conversation and appends the new messages.
    func save(_ conversation: Conversation, appending messages: [ChatMessage]) async throws
    /// Removes a conversation with its messages and the memories taken from it.
    func delete(conversationID: UUID) async throws
}
