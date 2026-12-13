//
//  ChatRecords.swift
//  DBData
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Foundation
import SwiftData

// MARK: - Conversation
@Model
final class ConversationRecord {
    @Attribute(.unique) var id: UUID
    var ownerID: UUID
    var title: String
    var createdAt: Date
    var updatedAt: Date
    var summary: String?
    var summarizedCount: Int

    init(_ conversation: Conversation) {
        id = conversation.id
        ownerID = conversation.ownerID
        title = conversation.title
        createdAt = conversation.createdAt
        updatedAt = conversation.updatedAt
        summary = conversation.summary
        summarizedCount = conversation.summarizedCount
    }

    func update(with conversation: Conversation) {
        title = conversation.title
        updatedAt = conversation.updatedAt
        summary = conversation.summary
        summarizedCount = conversation.summarizedCount
    }

    var entity: Conversation {
        Conversation(
            id: id, ownerID: ownerID, title: title, createdAt: createdAt, updatedAt: updatedAt,
            summary: summary, summarizedCount: summarizedCount
        )
    }
}

// MARK: - Message
@Model
final class MessageRecord {
    @Attribute(.unique) var id: UUID
    var conversationID: UUID
    var role: String
    var text: String
    var createdAt: Date

    init(_ message: ChatMessage) {
        id = message.id
        conversationID = message.conversationID
        role = message.role.rawValue
        text = message.text
        createdAt = message.createdAt
    }

    var entity: ChatMessage? {
        ChatMessage.Role(rawValue: role).map {
            ChatMessage(id: id, conversationID: conversationID, role: $0, text: text, createdAt: createdAt)
        }
    }
}

// MARK: - Memory
@Model
final class MemoryRecord {
    @Attribute(.unique) var id: UUID
    var ownerID: UUID
    var conversationID: UUID
    var text: String
    var concepts: [String]
    var vector: Data?
    var createdAt: Date

    init(_ memory: MemoryItem) {
        id = memory.id
        ownerID = memory.ownerID
        conversationID = memory.conversationID
        text = memory.text
        concepts = memory.concepts
        vector = memory.vector.map { values in values.withUnsafeBytes { Data($0) } }
        createdAt = memory.createdAt
    }

    var entity: MemoryItem {
        MemoryItem(
            id: id, ownerID: ownerID, conversationID: conversationID, text: text, concepts: concepts,
            vector: vector.map(Self.values), createdAt: createdAt
        )
    }

    private static func values(_ data: Data) -> [Float] {
        data.withUnsafeBytes { buffer in
            stride(from: 0, to: buffer.count - buffer.count % MemoryLayout<Float>.size, by: MemoryLayout<Float>.size)
                .map { buffer.loadUnaligned(fromByteOffset: $0, as: Float.self) }
        }
    }
}
