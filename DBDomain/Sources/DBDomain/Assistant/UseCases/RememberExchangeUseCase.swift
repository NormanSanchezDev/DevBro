//
//  RememberExchangeUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Indexes what an exchange taught about the person. When the model cannot extract it,
/// the question itself is remembered without concepts.
public struct RememberExchangeUseCase: Sendable {
    private let memory: any MemoryRepository
    private let assistant: any ChatAssistantRepository
    private let embedding: any TextEmbeddingRepository

    public init(
        memory: any MemoryRepository,
        assistant: any ChatAssistantRepository,
        embedding: any TextEmbeddingRepository
    ) {
        self.memory = memory
        self.assistant = assistant
        self.embedding = embedding
    }

    public func execute(_ exchange: SendMessageUseCase.Exchange) async throws {
        let draft = (try? await assistant.memory(question: exchange.question.text, answer: exchange.answer.text))
            ?? MemoryDraft(text: exchange.question.text, concepts: [])
        try await memory.add(MemoryItem(
            ownerID: exchange.conversation.ownerID,
            conversationID: exchange.conversation.id,
            text: draft.text,
            concepts: draft.concepts,
            vector: await embedding.vector(for: draft.text),
            createdAt: exchange.answer.createdAt
        ))
    }
}
