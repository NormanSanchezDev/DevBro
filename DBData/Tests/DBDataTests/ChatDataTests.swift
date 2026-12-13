//
//  ChatDataTests.swift
//  DBDataTests
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBCore
import DBDomain
import Foundation
import Testing
@testable import DBData

// MARK: - Chat store

@Test func chatStorePersistsSessionsAcrossLaunches() async throws {
    let file = temporaryFile("chat.store")
    let owner = UUID()
    var conversation = Conversation(ownerID: owner, title: "Actores", createdAt: .distantPast, updatedAt: .distantPast)
    let question = ChatMessage(conversationID: conversation.id, role: .user, text: "hola",
                               createdAt: Date(timeIntervalSince1970: 1))
    let answer = ChatMessage(conversationID: conversation.id, role: .assistant, text: "qué tal",
                             createdAt: Date(timeIntervalSince1970: 2))
    let memory = MemoryItem(ownerID: owner, conversationID: conversation.id, text: "Uses Swift",
                            concepts: ["swift"], vector: [0.5, -1], createdAt: .distantPast)
    let first = try ChatStore.make(file: file)
    try await first.save(conversation, appending: [answer, question])
    try await first.add(memory)

    let reopened = try ChatStore.make(file: file)
    conversation.summary = "resumen"
    conversation.summarizedCount = 2
    conversation.updatedAt = .now
    let newer = Conversation(ownerID: owner, title: "Otra", createdAt: .distantPast, updatedAt: .distantPast)
    try await reopened.save(newer, appending: [])
    try await reopened.save(conversation, appending: [])
    #expect(try await reopened.conversations(ownerID: owner) == [conversation, newer])
    #expect(try await reopened.messages(conversationID: conversation.id) == [question, answer])
    #expect(try await reopened.memories(ownerID: owner) == [memory])
    #expect(try await reopened.conversations(ownerID: UUID()).isEmpty)

    try await reopened.delete(conversationID: conversation.id)
    #expect(try await reopened.conversations(ownerID: owner) == [newer])
    #expect(try await reopened.messages(conversationID: conversation.id).isEmpty)
    #expect(try await reopened.memories(ownerID: owner).isEmpty)
}

@Test func forgettingKeepsConversations() async throws {
    let store = try ChatStore.make(file: nil)
    let owner = UUID()
    let conversation = Conversation(ownerID: owner, title: "t", createdAt: .now, updatedAt: .now)
    try await store.save(conversation, appending: [])
    try await store.add(MemoryItem(ownerID: owner, conversationID: conversation.id, text: "m", concepts: [],
                                   vector: nil, createdAt: .now))
    #expect(try await store.memories(ownerID: owner).first?.vector == nil)
    try await store.deleteMemories(ownerID: owner)
    #expect(try await store.memories(ownerID: owner).isEmpty)
    #expect(try await store.conversations(ownerID: owner).count == 1)
}

@Test func unreadableStoreFallsBackToMemory() async throws {
    let file = temporaryFile("broken.store")
    try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    try Data("not a database".utf8).write(to: file)
    let store = try ChatStore.make(file: file)
    #expect(try await store.conversations(ownerID: UUID()).isEmpty)
}

// MARK: - Quizzes

@Test func quizRepositoryStoresAttemptsAndSetsDamagedContentAside() async throws {
    let file = temporaryFile("quizzes.json")
    let repository = QuizRepositoryImpl(source: AssessmentFileDataSource(file: file))
    let owner = UUID()
    let attempt = QuizAttempt(ownerID: owner, area: .concurrency, questionIDs: ["q"], correctCount: 1,
                              completedAt: .now)
    #expect(try await repository.attempts(ownerID: owner).isEmpty)
    try await repository.save(attempt)
    try await repository.save(attempt)
    #expect(try await repository.attempts(ownerID: owner).count == 2)
    #expect(try await repository.attempts(ownerID: UUID()).isEmpty)
    try Data("{".utf8).write(to: file)
    #expect(try await repository.attempts(ownerID: owner).isEmpty)
    let siblings = try FileManager.default.contentsOfDirectory(atPath: file.deletingLastPathComponent().path())
    #expect(siblings.contains { $0.contains("corrupt-") })
}

// MARK: - Assistant adapter

@Test func assistantFailuresAreTranslatedToTheDomain() {
    func translated(_ error: any Error) -> AssistantError? {
        BroIntelligenceAssistantRepository.translate(error) as? AssistantError
    }
    #expect(translated(IntelligenceError.modelUnavailable(.deviceNotEligible)) == .unavailable(.deviceNotEligible))
    #expect(translated(IntelligenceError.modelUnavailable(.appleIntelligenceNotEnabled)) == .unavailable(.notEnabled))
    #expect(translated(IntelligenceError.modelUnavailable(.modelNotReady)) == .unavailable(.notReady))
    #expect(translated(IntelligenceError.modelUnavailable(.unknown)) == .unavailable(.notReady))
    #expect(translated(IntelligenceError.invalidAnalysis) == .failed)
    #expect(BroIntelligenceAssistantRepository.translate(CancellationError()) is CancellationError)
}

@Test func assistantRejectsAnEmptyMessageBeforeUsingTheModel() async {
    let assistant = BroIntelligenceAssistantRepository(core: BroIntelligenceCore())
    await #expect(throws: AssistantError.failed) {
        try await assistant.reply(to: " ", context: .init())
    }
}

@Test func embedderHasNoVectorForEmptyText() async {
    #expect(await BroEmbeddingRepository().vector(for: "") == nil)
}

// MARK: - Fixtures

private func temporaryFile(_ name: String) -> URL {
    FileManager.default.temporaryDirectory.appending(path: "DBDataTests/\(UUID().uuidString)/\(name)")
}
