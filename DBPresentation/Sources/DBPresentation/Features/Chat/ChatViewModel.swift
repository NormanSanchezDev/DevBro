//
//  ChatViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Foundation
import Observation

@MainActor
@Observable
final class ChatViewModel {
    let uiState = ChatUI()
    var draft = ""
    private(set) var messages: [ChatMessage] = []
    private(set) var pendingQuestion: String?
    private(set) var conversation: Conversation?
    private(set) var asksToResume = false
    private var handledVisit: Int?
    private var generation = 0
    /// Memory and summary of the last exchange, written after its answer is on screen.
    private(set) var indexing: Task<Void, Never>?
    private let user: AuthUser
    private let session: AppSessionViewModel
    private let router: MainRouter
    private let assistant: AssistantUseCases

    // MARK: - Initializer
    init(user: AuthUser, session: AppSessionViewModel, router: MainRouter, assistant: AssistantUseCases) {
        self.user = user
        self.session = session
        self.router = router
        self.assistant = assistant
    }

    var sending: Bool { pendingQuestion != nil }
    var isEmpty: Bool { messages.isEmpty && !sending }
    var visit: Int { router.chatVisits }
    var chosenConversation: UUID? { router.conversationToResume }

    // MARK: - Actions

    /// Opens a chosen session, offers to resume one when the section is entered, and drops
    /// the current one when it was deleted from the history.
    func appear() async {
        if await resumeChosen() { return }
        let saved = await savedConversations()
        if handledVisit != router.chatVisits {
            handledVisit = router.chatVisits
            asksToResume = !saved.isEmpty
        } else if let conversation, !saved.contains(where: { $0.id == conversation.id }) {
            startNew()
        }
    }

    @discardableResult
    func resumeChosen() async -> Bool {
        guard let id = router.takeConversationToResume() else { return false }
        handledVisit = router.chatVisits
        await indexing?.value
        guard let chosen = await savedConversations().first(where: { $0.id == id }) else { return true }
        do {
            let loaded = try await assistant.load.execute(conversationID: id)
            startNew()
            conversation = chosen
            messages = loaded
        } catch {
            session.report(.storageFailed)
        }
        return true
    }

    func startNew() {
        generation += 1
        asksToResume = false
        conversation = nil
        messages = []
        pendingQuestion = nil
    }

    /// Leaves a new session behind, in case nothing is chosen in the history.
    func openHistory() {
        startNew()
        router.push(.chatHistory)
    }

    func send() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !sending else { return }
        draft = ""
        pendingQuestion = text
        let request = generation
        await indexing?.value
        do {
            let exchange = try await assistant.send.execute(text, in: conversation, ownerID: user.id)
            index(exchange)
            guard request == generation else { return }
            conversation = exchange.conversation
            messages += [exchange.question, exchange.answer]
            pendingQuestion = nil
        } catch {
            guard request == generation else { return }
            pendingQuestion = nil
            draft = text
            if !(error is CancellationError) {
                session.report(.init(assistant: error))
            }
        }
    }

    private func index(_ exchange: SendMessageUseCase.Exchange) {
        indexing = Task { [weak self, assistant] in
            try? await assistant.remember.execute(exchange)
            guard let compacted = try? await assistant.compact.execute(exchange.conversation),
                  let self, self.conversation?.id == compacted.id else { return }
            self.conversation = compacted
        }
    }

    private func savedConversations() async -> [Conversation] {
        (try? await assistant.list.execute(ownerID: user.id)) ?? []
    }
}
