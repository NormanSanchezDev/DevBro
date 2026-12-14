//
//  SendMessageUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Answers a message with the memory of the session and of earlier ones. The exchange is
/// stored only after the answer arrives, so a failure leaves no half conversation behind.
public struct SendMessageUseCase: Sendable {
    /// A stored question with its answer.
    public struct Exchange: Sendable, Equatable {
        public let conversation: Conversation
        public let question: ChatMessage
        public let answer: ChatMessage
    }

    private static let titleLength = 60

    private let conversations: any ConversationRepository
    private let memory: any MemoryRepository
    private let assistant: any ChatAssistantRepository
    private let embedding: any TextEmbeddingRepository
    private let ranker: MemoryRanker
    private let recall = ConversationRecall()

    public init(
        conversations: any ConversationRepository,
        memory: any MemoryRepository,
        assistant: any ChatAssistantRepository,
        embedding: any TextEmbeddingRepository,
        ranker: MemoryRanker = .init()
    ) {
        self.conversations = conversations
        self.memory = memory
        self.assistant = assistant
        self.embedding = embedding
        self.ranker = ranker
    }

    public func execute(
        _ text: String,
        in conversation: Conversation?,
        ownerID: UUID,
        date: Date = .now
    ) async throws -> Exchange {
        var current = conversation ?? Conversation(
            ownerID: ownerID,
            title: String(text.prefix(Self.titleLength)),
            createdAt: date,
            updatedAt: date
        )
        let history = try await conversations.messages(conversationID: current.id)
        let remembered = (try? await memory.memories(ownerID: ownerID)) ?? []
        let vector = remembered.isEmpty ? nil : await embedding.vector(for: text)
        let reply = try await assistant.reply(to: text, context: .init(
            messages: Array(history.dropFirst(current.summarizedCount)),
            summary: current.summary,
            excerpts: recall.excerpts(
                for: text, vector: vector,
                memories: remembered.filter { $0.conversationID == current.id },
                older: Array(history.prefix(current.summarizedCount))
            ),
            memories: ranker.rank(
                remembered.filter { $0.conversationID != current.id }, query: text, vector: vector
            ).map(\.text)
        ))
        let question = ChatMessage(conversationID: current.id, role: .user, text: text, createdAt: date)
        let answer = ChatMessage(conversationID: current.id, role: .assistant, text: reply, createdAt: date.addingTimeInterval(0.001))
        current.updatedAt = date
        try await conversations.save(current, appending: [question, answer])
        return Exchange(conversation: current, question: question, answer: answer)
    }
}
