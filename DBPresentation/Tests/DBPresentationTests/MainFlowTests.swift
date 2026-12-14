//
//  MainFlowTests.swift
//  DBPresentationTests
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import DBDomain
import Foundation
import SwiftUI
import Testing
@testable import DBPresentation

// MARK: - Router

@MainActor
@Test func mainRouterKeepsOneHistoryPerTab() {
    let router = MainRouter()
    #expect(router.selection == "home")
    router.push(.chatHistory)
    router.push(.chatHistory)
    #expect(router[path: .home] == [.chatHistory])
    router.selection = "bro"
    router.select(.bro)
    #expect(router.tab == .bro && router.chatVisits == 1)
    #expect(router[path: .bro].isEmpty)
    router.pop()
    router.selection = "unknown"
    #expect(router.tab == .home)
    router.select(.bro)
    router.push(.chatHistory)
    let chosen = UUID()
    router.resume(chosen)
    #expect(router[path: .bro].isEmpty)
    #expect(router.takeConversationToResume() == chosen)
    #expect(router.takeConversationToResume() == nil)
    #expect(router.chatVisits == 2)
}

@Test func assistantFailuresHaveTheirOwnMessage() {
    #expect(FlowMessage(assistant: AssistantError.unavailable(.deviceNotEligible)) == .assistantNotEligible)
    #expect(FlowMessage(assistant: AssistantError.unavailable(.notEnabled)) == .assistantNotEnabled)
    #expect(FlowMessage(assistant: AssistantError.unavailable(.notReady)) == .assistantNotReady)
    #expect(FlowMessage(assistant: AssistantError.failed) == .assistantFailed)
    #expect(FlowMessage(assistant: CocoaError(.fileNoSuchFile)) == .assistantFailed)
}

@Test func broIsTheOnlyTabOfItsSectionAndTheOnlyProminentOne() {
    let bar = MainContainerUI().tabBar
    #expect(bar.sections.map { $0.sectionTabs.map(\.id) } == [[MainTab.bro.rawValue]])
    let all = bar.tabs + bar.sections.flatMap(\.sectionTabs)
    #expect(all.filter(\.isProminent).map(\.id) == [MainTab.bro.rawValue])
}

// MARK: - Practice

@MainActor
@Test func practiceRoundIsGradedStoredAndUnlocksAchievements() async throws {
    let flow = MainFlowFixture()
    let quizzes = QuizesViewModel(user: flow.user, session: flow.session, router: flow.router, list: flow.practice.list)
    await quizzes.load()
    #expect(quizzes.summaries.count == KnowledgeArea.allCases.count)
    quizzes.open(.concurrency)
    #expect(flow.router[path: .home] == [.quiz(.concurrency)])

    let round = flow.quizViewModel(.concurrency)
    #expect(round.question == nil && round.total == 0)
    await round.load(language: "en")
    try render(PracticeQuizView(viewModel: round))
    round.select("unknown")
    await round.advance()
    #expect(round.index == 0 && round.selection.isEmpty)
    while let question = round.question {
        if question.allowsMultipleSelection {
            round.select("c")
            round.select("c")
        }
        question.correctOptionIDs.forEach(round.select)
        try render(PracticeQuizView(viewModel: round))
        await round.advance()
    }
    #expect(round.attempt?.score == 100)
    try render(PracticeQuizView(viewModel: round))
    round.close()
    #expect(flow.router[path: .home].isEmpty)

    await quizzes.load()
    #expect(quizzes.summaries.first { $0.area == .concurrency }?.bestScore == 100)
    try render(QuizesView(viewModel: quizzes))
    let achievements = AchievementsViewModel(user: flow.user, session: flow.session, get: flow.practice.achievements)
    await achievements.load()
    #expect(achievements.achievements.first { $0.kind == .perfectQuiz }?.isUnlocked == true)
    try render(AchievementsView(viewModel: achievements))
}

@MainActor
@Test func practiceFailuresAreReportedInTheDialog() async throws {
    let flow = MainFlowFixture()
    await flow.store.failStorage()
    let quizzes = QuizesViewModel(user: flow.user, session: flow.session, router: flow.router, list: flow.practice.list)
    await quizzes.load()
    #expect(flow.session.notice == .storageFailed)
    let achievements = AchievementsViewModel(user: flow.user, session: flow.session, get: flow.practice.achievements)
    flow.session.dismissNotice()
    await achievements.load()
    #expect(flow.session.notice == .storageFailed)
    let round = flow.quizViewModel(.concurrency)
    await round.load(language: "en")
    #expect(round.failed && flow.session.notice == .practiceFailed)
    try render(PracticeQuizView(viewModel: round))
}

@MainActor
@Test func unsavedRoundCanBeSubmittedAgain() async {
    let flow = MainFlowFixture()
    let round = flow.quizViewModel(.concurrency)
    await round.load(language: "en")
    while round.index + 1 < round.total {
        round.select("a")
        await round.advance()
    }
    round.select("a")
    await flow.store.failStorage()
    await round.advance()
    #expect(round.attempt == nil && flow.session.notice == .saveFailed)
}

// MARK: - Chat

@MainActor
@Test func chatSavesTheSessionAndOffersToResumeItOnTheNextVisit() async throws {
    let flow = MainFlowFixture()
    flow.router.select(.bro)
    let chat = flow.chatViewModel()
    await chat.appear()
    #expect(!chat.asksToResume && chat.isEmpty)
    try render(ChatView(viewModel: chat))
    chat.draft = "   "
    await chat.send()
    #expect(chat.messages.isEmpty)
    chat.draft = "What is an actor?"
    await chat.send()
    await chat.indexing?.value
    #expect(chat.messages.map(\.text) == ["What is an actor?", "Re: What is an actor?"])
    #expect(chat.draft.isEmpty && !chat.sending)
    try render(ChatView(viewModel: chat))

    flow.router.select(.home)
    flow.router.select(.bro)
    await chat.appear()
    #expect(chat.asksToResume)
    chat.openHistory()
    #expect(!chat.asksToResume && chat.messages.count == 2)
    #expect(flow.router[path: .bro] == [.chatHistory])

    let history = flow.historyViewModel()
    await history.search()
    #expect(history.loaded && history.conversations.count == 1)
    try render(ChatHistoryView(viewModel: history))
    history.choose(try #require(history.conversations.first))
    #expect(flow.router[path: .bro].isEmpty)
    await chat.appear()
    #expect(chat.messages.count == 2 && !chat.asksToResume)
    #expect(chat.conversation?.title == "What is an actor?")
}

@MainActor
@Test func deletingTheOpenSessionLeavesANewOne() async throws {
    let flow = MainFlowFixture()
    flow.router.select(.bro)
    let chat = flow.chatViewModel()
    await chat.appear()
    chat.draft = "hello"
    await chat.send()
    await chat.indexing?.value
    let history = flow.historyViewModel()
    history.query = "nothing like it"
    await history.search()
    #expect(history.conversations.isEmpty)
    try render(ChatHistoryView(viewModel: history))
    history.query = ""
    await history.search()
    await history.delete(try #require(history.conversations.first))
    #expect(history.conversations.isEmpty)
    await chat.appear()
    #expect(chat.conversation == nil && chat.messages.isEmpty)
    flow.router.resume(UUID())
    #expect(await chat.resumeChosen())
    #expect(chat.conversation == nil)
}

@MainActor
@Test func failedAnswerKeepsTheDraftAndExplains() async {
    let flow = MainFlowFixture()
    let chat = flow.chatViewModel()
    await flow.store.failModel(.unavailable(.notEnabled))
    chat.draft = "hello"
    await chat.send()
    #expect(chat.draft == "hello" && !chat.sending && chat.messages.isEmpty)
    #expect(flow.session.notice == .assistantNotEnabled)
}

@MainActor
@Test func historyFailuresAreReported() async {
    let flow = MainFlowFixture()
    let history = flow.historyViewModel()
    await flow.store.failStorage()
    await history.search()
    #expect(flow.session.notice == .storageFailed)
    flow.session.dismissNotice()
    await history.delete(.init(ownerID: flow.user.id, title: "t", createdAt: .now, updatedAt: .now))
    #expect(flow.session.notice == .storageFailed)
}

@MainActor
@Test func backLeavesTheChatForTheSectionItCameFrom() {
    let flow = MainFlowFixture()
    flow.router.select(.quizzes)
    flow.router.select(.bro)
    let chat = flow.chatViewModel()
    chat.leave()
    #expect(flow.router.tab == .quizzes)
}

@MainActor
@Test func eachSessionKeepsItsOwnUnsentText() async throws {
    let flow = MainFlowFixture()
    flow.router.select(.bro)
    let chat = flow.chatViewModel()
    await chat.appear()
    chat.draft = "first"
    await chat.send()
    await chat.indexing?.value
    let saved = try #require(chat.conversation)
    chat.draft = "typed in the first"
    chat.startNew()
    #expect(chat.draft.isEmpty)
    chat.draft = "typed in the new one"
    flow.router.resume(saved.id)
    #expect(await chat.resumeChosen())
    #expect(chat.draft == "typed in the first" && chat.messages.count == 2)
    chat.startNew()
    #expect(chat.draft == "typed in the new one")
}

@MainActor
@Test func anAnswerThatArrivesAfterSwitchingStaysInItsSession() async throws {
    let flow = MainFlowFixture()
    flow.router.select(.bro)
    let chat = flow.chatViewModel()
    await chat.appear()
    chat.draft = "first"
    await chat.send()
    await chat.indexing?.value
    let saved = try #require(chat.conversation)
    await flow.store.holdReplies()
    chat.draft = "second"
    let sending = Task { await chat.send() }
    await flow.store.waitForHeldReply()
    chat.startNew()
    #expect(chat.messages.isEmpty && !chat.sending)
    flow.router.resume(saved.id)
    #expect(await chat.resumeChosen())
    #expect(chat.pendingQuestion == "second")
    await flow.store.releaseReplies()
    await sending.value
    #expect(chat.messages.map(\.text) == ["first", "Re: first", "second", "Re: second"])
    #expect(!chat.sending)
}

// MARK: - Home and settings

@MainActor
@Test func homeOpensTheOtherSections() async throws {
    let flow = MainFlowFixture()
    let home = HomeViewModel(user: flow.user, session: flow.session, router: flow.router,
                             assessments: AppDependencies.preview.assessment.get)
    await home.load()
    try render(HomeView(viewModel: home))
    home.openQuizzes()
    #expect(flow.router.tab == .quizzes)
    home.openChat()
    #expect(flow.router.tab == .bro)
    #expect(home.uiState.cards.count == 5)
    for card in home.uiState.cards {
        home.open(card)
        #expect(flow.router.tab == (card == .skills ? .quizzes : .bro))
        #expect(card.model.actions == nil && card.model.onClose == nil)
        try render(DBComplexCard(model: card.model) { _ in home.open(card) })
    }
}

@MainActor
@Test func settingsEraseTheMemoryOnlyAfterConfirming() async throws {
    let flow = MainFlowFixture()
    let settings = SettingsViewModel(user: flow.user, session: flow.session,
                                     signOut: AppDependencies.preview.authentication.signOut,
                                     forget: flow.assistant.forget)
    settings.askToForget()
    try render(SettingsView(viewModel: settings))
    settings.cancelForgetting()
    #expect(!settings.asksToForget)
    #expect(await flow.store.erasures == 0)
    settings.askToForget()
    await settings.forgetMemories()
    #expect(!settings.asksToForget)
    #expect(await flow.store.erasures == 1)
    await flow.store.failStorage()
    await settings.forgetMemories()
    #expect(flow.session.notice == .storageFailed)
}

// MARK: - Fixtures

@MainActor
private func render(_ view: some View) throws {
    let renderer = ImageRenderer(content: view.frame(width: 390, height: 844))
    #expect(try #require(renderer.cgImage).width == 390)
}

@MainActor
private struct MainFlowFixture {
    let user = AuthUser.preview
    let session = AppSessionViewModel.preview(root: .main)
    let router = MainRouter()
    let store = MainFlowStore()

    var practice: PracticeUseCases {
        .init(bank: TestBank(), quizzes: store, assessments: TestAssessments(), conversations: store)
    }

    var assistant: AssistantUseCases {
        .init(conversations: store, memory: store, assistant: store, embedding: store)
    }

    func quizViewModel(_ area: KnowledgeArea) -> PracticeQuizViewModel {
        .init(area: area, user: user, session: session, router: router, practice: practice,
              assessments: AppDependencies.preview.assessment.get)
    }

    func chatViewModel() -> ChatViewModel {
        .init(user: user, session: session, router: router, assistant: assistant)
    }

    func historyViewModel() -> ChatHistoryViewModel {
        .init(user: user, session: session, router: router, assistant: assistant)
    }
}

private actor MainFlowStore: QuizRepository, ConversationRepository, MemoryRepository,
    ChatAssistantRepository, TextEmbeddingRepository {
    private(set) var erasures = 0
    private var failingStorage = false
    private var modelFailure: AssistantError?
    private var quizAttempts: [QuizAttempt] = []
    private var saved: [Conversation] = []
    private var sent: [UUID: [ChatMessage]] = [:]
    private var remembered: [MemoryItem] = []
    private var holding = false
    private var held: CheckedContinuation<Void, Never>?

    func failStorage() { failingStorage = true }
    func failModel(_ error: AssistantError) { modelFailure = error }
    func holdReplies() { holding = true }

    func waitForHeldReply() async {
        while held == nil { await Task.yield() }
    }

    func releaseReplies() {
        holding = false
        held?.resume()
        held = nil
    }

    private func check() throws {
        if failingStorage { throw CocoaError(.fileWriteNoPermission) }
    }

    func attempts(ownerID: UUID) throws -> [QuizAttempt] {
        try check()
        return quizAttempts
    }

    func save(_ attempt: QuizAttempt) throws {
        try check()
        quizAttempts.append(attempt)
    }

    func conversations(ownerID: UUID) throws -> [Conversation] {
        try check()
        return saved
    }

    func messages(conversationID: UUID) throws -> [ChatMessage] { sent[conversationID] ?? [] }

    func save(_ conversation: Conversation, appending messages: [ChatMessage]) {
        saved.removeAll { $0.id == conversation.id }
        saved.append(conversation)
        sent[conversation.id, default: []] += messages
    }

    func delete(conversationID: UUID) throws {
        try check()
        saved.removeAll { $0.id == conversationID }
    }

    func memories(ownerID: UUID) -> [MemoryItem] { remembered }
    func add(_ memory: MemoryItem) { remembered.append(memory) }

    func deleteMemories(ownerID: UUID) throws {
        try check()
        erasures += 1
        remembered = []
    }

    func reply(to message: String, context: AssistantContext) async throws -> String {
        if holding {
            await withCheckedContinuation { held = $0 }
        }
        if let modelFailure { throw modelFailure }
        return "Re: \(message)"
    }

    func summarize(previous: String?, messages: [ChatMessage]) -> String { "" }
    func memory(question: String, answer: String) -> MemoryDraft { .init(text: question, concepts: []) }
    func vector(for text: String) -> [Float]? { nil }
}
