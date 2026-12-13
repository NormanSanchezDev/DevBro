//
//  ChatStore.swift
//  DBData
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Foundation
import SwiftData

/// Keeps conversations, messages and memories in a SwiftData store on the device.
@ModelActor
public actor ChatStore: ConversationRepository, MemoryRepository {
    /// Opens the store at a file. Without a file, or when it cannot be opened, the data
    /// lives only as long as the app.
    public static func make(file: URL?) throws -> ChatStore {
        let schema = Schema([ConversationRecord.self, MessageRecord.self, MemoryRecord.self])
        if let file {
            try? FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(), withIntermediateDirectories: true
            )
            let configuration = ModelConfiguration(schema: schema, url: file)
            if let container = try? ModelContainer(for: schema, configurations: configuration) {
                return ChatStore(modelContainer: container)
            }
        }
        let memory = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return ChatStore(modelContainer: try ModelContainer(for: schema, configurations: memory))
    }

    // MARK: - Conversations
    public func conversations(ownerID: UUID) throws -> [Conversation] {
        try modelContext.fetch(FetchDescriptor<ConversationRecord>(
            predicate: #Predicate { $0.ownerID == ownerID },
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )).map(\.entity)
    }

    public func messages(conversationID: UUID) throws -> [ChatMessage] {
        try modelContext.fetch(FetchDescriptor<MessageRecord>(
            predicate: #Predicate { $0.conversationID == conversationID },
            sortBy: [SortDescriptor(\.createdAt)]
        )).compactMap(\.entity)
    }

    public func save(_ conversation: Conversation, appending messages: [ChatMessage]) throws {
        let id = conversation.id
        let stored = try modelContext.fetch(FetchDescriptor<ConversationRecord>(predicate: #Predicate { $0.id == id }))
        if let record = stored.first {
            record.update(with: conversation)
        } else {
            modelContext.insert(ConversationRecord(conversation))
        }
        for message in messages {
            modelContext.insert(MessageRecord(message))
        }
        try modelContext.save()
    }

    public func delete(conversationID: UUID) throws {
        try modelContext.delete(model: ConversationRecord.self, where: #Predicate { $0.id == conversationID })
        try modelContext.delete(model: MessageRecord.self, where: #Predicate { $0.conversationID == conversationID })
        try modelContext.delete(model: MemoryRecord.self, where: #Predicate { $0.conversationID == conversationID })
        try modelContext.save()
    }

    // MARK: - Memories
    public func memories(ownerID: UUID) throws -> [MemoryItem] {
        try modelContext.fetch(FetchDescriptor<MemoryRecord>(
            predicate: #Predicate { $0.ownerID == ownerID },
            sortBy: [SortDescriptor(\.createdAt)]
        )).map(\.entity)
    }

    public func add(_ memory: MemoryItem) throws {
        modelContext.insert(MemoryRecord(memory))
        try modelContext.save()
    }

    public func deleteMemories(ownerID: UUID) throws {
        try modelContext.delete(model: MemoryRecord.self, where: #Predicate { $0.ownerID == ownerID })
        try modelContext.save()
    }
}
