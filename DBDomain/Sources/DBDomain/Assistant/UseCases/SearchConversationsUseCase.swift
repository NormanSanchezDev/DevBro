//
//  SearchConversationsUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Finds conversations by meaning, through their memories, and by title.
public struct SearchConversationsUseCase: Sendable {
    private let conversations: any ConversationRepository
    private let memory: any MemoryRepository
    private let embedding: any TextEmbeddingRepository
    private let ranker: MemoryRanker

    public init(
        conversations: any ConversationRepository,
        memory: any MemoryRepository,
        embedding: any TextEmbeddingRepository,
        ranker: MemoryRanker = .init(limit: 20)
    ) {
        self.conversations = conversations
        self.memory = memory
        self.embedding = embedding
        self.ranker = ranker
    }

    /// - Returns: The matches, those found by meaning first. A blank query returns everything.
    public func execute(query: String, ownerID: UUID) async throws -> [Conversation] {
        let all = try await conversations.conversations(ownerID: ownerID)
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return all }
        let memories = try await memory.memories(ownerID: ownerID)
        let related = ranker.rank(memories, query: query, vector: await embedding.vector(for: query))
        let titled = all.filter { $0.title.localizedStandardContains(query) }.map(\.id)
        var found = Set<UUID>()
        return (related.map(\.conversationID) + titled)
            .filter { found.insert($0).inserted }
            .compactMap { id in all.first { $0.id == id } }
    }
}
