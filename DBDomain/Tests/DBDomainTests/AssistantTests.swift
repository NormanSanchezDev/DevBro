//
//  AssistantTests.swift
//  DBDomainTests
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation
import Testing
@testable import DBDomain

// MARK: - Ranking

@Test func rankerRecallsBySimilarityAndByTheConceptGraph() {
    let owner = UUID()
    let swift = memory(owner, "Writes Swift", concepts: ["Swift"], vector: [1, 0])
    let actors = memory(owner, "Studies actors", concepts: ["swift", "Concurrencia"], vector: [0, 1])
    let cooking = memory(owner, "Likes cooking", concepts: ["cocina"], vector: [0, 1])
    let ranked = MemoryRanker().rank([cooking, actors, swift], query: "hola", vector: [1, 0])
    #expect(ranked.map(\.id) == [swift.id, actors.id])
    let named = MemoryRanker().rank([swift, cooking], query: "Una receta de COCINA", vector: nil)
    #expect(named.map(\.id) == [cooking.id])
    #expect(MemoryRanker().rank([swift, cooking], query: "nada", vector: nil).isEmpty)
    #expect(MemoryRanker(limit: 1).rank([swift, actors], query: "swift", vector: nil).count == 1)
}

@Test func cosineNeedsComparableVectors() {
    #expect(MemoryRanker.cosine([1, 0], [1, 0]) == 1)
    #expect(MemoryRanker.cosine([1, 0], [1]) == 0)
    #expect(MemoryRanker.cosine([0, 0], [1, 0]) == 0)
    #expect(MemoryRanker.cosine(nil, [1]) == 0)
}

// MARK: - Sessions

@Test func sendingStoresTheExchangeWithTheContextOfTheSession() async throws {
    let store = ChatStub()
    let model = ModelDouble()
    let owner = UUID()
    let send = SendMessageUseCase(conversations: store, memory: store, assistant: model, embedding: VectorDouble())
    let first = try await send.execute("¿Qué es un actor?", in: nil, ownerID: owner)
    #expect(first.conversation.title == "¿Qué es un actor?")
    #expect(first.answer.text == "reply")
    await store.add(memory(owner, "Writes Swift", concepts: ["Swift"], vector: [1, 0]))
    await store.add(memory(owner, "From this session", concepts: ["Swift"], vector: [1, 0],
                           conversation: first.conversation.id))
    _ = try await send.execute("dame un ejemplo de eso", in: first.conversation, ownerID: owner)
    let context = try #require(await model.contexts.last)
    #expect(context.messages.map(\.text) == ["¿Qué es un actor?", "reply"])
    #expect(context.memories == ["Writes Swift"])
    #expect(try await LoadMessagesUseCase(repository: store).execute(conversationID: first.conversation.id).count == 4)
    #expect(try await ListConversationsUseCase(repository: store).execute(ownerID: owner).count == 1)
}

@Test func aFailedAnswerStoresNothing() async throws {
    let store = ChatStub()
    let model = ModelDouble()
    await model.fail()
    let owner = UUID()
    let send = SendMessageUseCase(conversations: store, memory: store, assistant: model, embedding: VectorDouble())
    await #expect(throws: AssistantError.failed) { try await send.execute("hola", in: nil, ownerID: owner) }
    #expect(await store.conversations(ownerID: owner).isEmpty)
}

@Test func rememberingFallsBackToTheQuestion() async throws {
    let store = ChatStub()
    let model = ModelDouble()
    let owner = UUID()
    let exchange = try await SendMessageUseCase(conversations: store, memory: store, assistant: model,
                                                embedding: VectorDouble())
        .execute("Uso Swift", in: nil, ownerID: owner)
    let remember = RememberExchangeUseCase(memory: store, assistant: model, embedding: VectorDouble())
    try await remember.execute(exchange)
    await model.fail()
    try await remember.execute(exchange)
    let stored = await store.memories(ownerID: owner)
    #expect(stored.map(\.text) == ["fact", "Uso Swift"])
    #expect(stored[0].concepts == ["Swift"] && stored[0].vector == [1, 0])
    #expect(stored[1].concepts.isEmpty)
    try await ForgetMemoriesUseCase(repository: store).execute(ownerID: owner)
    #expect(await store.memories(ownerID: owner).isEmpty)
}

@Test func compactionFoldsOnlyOldMessages() async throws {
    let store = ChatStub()
    let model = ModelDouble()
    let owner = UUID()
    let conversation = Conversation(ownerID: owner, title: "t", createdAt: .now, updatedAt: .now)
    let messages = (0..<12).map {
        ChatMessage(conversationID: conversation.id, role: .user, text: "\($0)", createdAt: .now)
    }
    try await store.save(conversation, appending: Array(messages.prefix(4)))
    let compact = CompactConversationUseCase(conversations: store, assistant: model)
    #expect(try await compact.execute(conversation) == conversation)
    try await store.save(conversation, appending: Array(messages.dropFirst(4)))
    let compacted = try await compact.execute(conversation)
    #expect(compacted.summary == "summary of 8" && compacted.summarizedCount == 8)
}

@Test func searchFindsByMeaningAndByTitle() async throws {
    let store = ChatStub()
    let owner = UUID()
    let byMeaning = Conversation(ownerID: owner, title: "Primera", createdAt: .now, updatedAt: .now)
    let byTitle = Conversation(ownerID: owner, title: "Sobre Kotlin", createdAt: .now, updatedAt: .now)
    try await store.save(byTitle, appending: [])
    try await store.save(byMeaning, appending: [])
    await store.add(memory(owner, "m", concepts: ["corrutinas"], vector: nil, conversation: byMeaning.id))
    let search = SearchConversationsUseCase(conversations: store, memory: store, embedding: VectorDouble())
    #expect(try await search.execute(query: "  ", ownerID: owner).count == 2)
    #expect(try await search.execute(query: "kotlin", ownerID: owner).map(\.id) == [byTitle.id])
    #expect(try await search.execute(query: "corrutinas", ownerID: owner).map(\.id) == [byMeaning.id])
    try await DeleteConversationUseCase(repository: store).execute(conversationID: byTitle.id)
    #expect(await store.conversations(ownerID: owner).map(\.id) == [byMeaning.id])
}

// MARK: - Fixtures

private func memory(
    _ owner: UUID,
    _ text: String,
    concepts: [String],
    vector: [Float]?,
    conversation: UUID = UUID()
) -> MemoryItem {
    .init(ownerID: owner, conversationID: conversation, text: text, concepts: concepts, vector: vector, createdAt: .now)
}

private actor ChatStub: ConversationRepository, MemoryRepository {
    private var saved: [Conversation] = []
    private var sent: [UUID: [ChatMessage]] = [:]
    private var remembered: [MemoryItem] = []

    func conversations(ownerID: UUID) -> [Conversation] { saved.filter { $0.ownerID == ownerID } }
    func messages(conversationID: UUID) -> [ChatMessage] { sent[conversationID] ?? [] }
    func save(_ conversation: Conversation, appending messages: [ChatMessage]) {
        saved.removeAll { $0.id == conversation.id }
        saved.append(conversation)
        sent[conversation.id, default: []] += messages
    }
    func delete(conversationID: UUID) {
        saved.removeAll { $0.id == conversationID }
    }
    func memories(ownerID: UUID) -> [MemoryItem] { remembered.filter { $0.ownerID == ownerID } }
    func add(_ memory: MemoryItem) { remembered.append(memory) }
    func deleteMemories(ownerID: UUID) { remembered.removeAll { $0.ownerID == ownerID } }
}

private actor ModelDouble: ChatAssistantRepository {
    var contexts: [AssistantContext] = []
    private var failing = false

    func fail() { failing = true }
    func reply(to message: String, context: AssistantContext) throws -> String {
        if failing { throw AssistantError.failed }
        contexts.append(context)
        return "reply"
    }
    func summarize(previous: String?, messages: [ChatMessage]) -> String { "summary of \(messages.count)" }
    func memory(question: String, answer: String) throws -> MemoryDraft {
        if failing { throw AssistantError.failed }
        return .init(text: "fact", concepts: ["Swift"])
    }
}

private struct VectorDouble: TextEmbeddingRepository {
    func vector(for text: String) -> [Float]? { [1, 0] }
}

// MARK: - Long sessions

@Test func rankerIgnoresSimilaritiesThatDoNotStandOut() {
    let owner = UUID()
    let close = memory(owner, "close", concepts: [], vector: [1, 0])
    let others = (0..<5).map { memory(owner, "far \($0)", concepts: [], vector: [0.83, 0.55]) }
    let ranked = MemoryRanker().rank(others + [close], query: "nada", vector: [1, 0])
    #expect(ranked.map(\.id) == [close.id])
}

@Test func rankerNamesConceptsByWholeWords() {
    let owner = UUID()
    let design = memory(owner, "Draws interfaces", concepts: ["ui"], vector: nil)
    let actors = memory(owner, "Studies actors", concepts: ["actors"], vector: nil)
    #expect(MemoryRanker().rank([design], query: "quiero aprender", vector: nil).isEmpty)
    #expect(MemoryRanker().rank([design, actors], query: "what is an actor", vector: nil).map(\.id) == [actors.id])
}

@Test func aResumedSessionRecallsTheSummarizedExchangeItAsksAbout() async throws {
    let store = ChatStub()
    let model = ModelDouble()
    let owner = UUID()
    let send = SendMessageUseCase(conversations: store, memory: store, assistant: model, embedding: VectorDouble())
    let first = try await send.execute("¿Qué es un actor?", in: nil, ownerID: owner,
                                       date: Date(timeIntervalSince1970: 100))
    await store.add(MemoryItem(ownerID: owner, conversationID: first.conversation.id, text: "asked about actors",
                               concepts: ["actor"], vector: nil, createdAt: first.answer.createdAt))
    var compacted = first.conversation
    compacted.summary = "summary"
    compacted.summarizedCount = 2
    _ = try await send.execute("otro ejemplo de actor", in: compacted, ownerID: owner,
                               date: Date(timeIntervalSince1970: 200))
    let context = try #require(await model.contexts.last)
    #expect(context.messages.isEmpty && context.memories.isEmpty)
    #expect(context.excerpts == ["Person: ¿Qué es un actor?\nDevBro: reply"])
}

@Test func compactionWorksThroughABacklogInBoundedBatches() async throws {
    let store = ChatStub()
    let conversation = Conversation(ownerID: UUID(), title: "t", createdAt: .now, updatedAt: .now)
    let messages = (0..<30).map {
        ChatMessage(conversationID: conversation.id, role: .user, text: "\($0)", createdAt: .now)
    }
    try await store.save(conversation, appending: messages)
    let compact = CompactConversationUseCase(conversations: store, assistant: ModelDouble())
    let compacted = try await compact.execute(conversation)
    #expect(compacted.summary == "summary of 8" && compacted.summarizedCount == 8)
}
