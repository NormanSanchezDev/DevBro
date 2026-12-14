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
    /// Unsent text of the sessions that are not on screen. `nil` is the unsaved one.
    private var drafts: [UUID?: String] = [:]
    /// Questions of saved sessions whose answer has not arrived.
    private var unanswered: [UUID: String] = [:]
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
            show(chosen, messages: loaded)
        } catch {
            session.report(.storageFailed)
        }
        return true
    }

    func startNew() {
        show(nil, messages: [])
    }

    /// Keeps the current session, in case nothing is chosen in the history.
    func openHistory() {
        asksToResume = false
        router.push(.chatHistory)
    }

    func leave() {
        asksToResume = false
        router.leaveChat()
    }

    func send() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !sending else { return }
        draft = ""
        pendingQuestion = text
        let request = generation
        let sentFrom = conversation
        if let sentFrom { unanswered[sentFrom.id] = text }
        defer {
            if let sentFrom { unanswered[sentFrom.id] = nil }
        }
        await indexing?.value
        do {
            let exchange = try await assistant.send.execute(text, in: conversation(for: sentFrom), ownerID: user.id)
            index(exchange)
            guard isShowing(sentFrom, since: request) else { return }
            conversation = exchange.conversation
            if !messages.contains(where: { $0.id == exchange.question.id }) {
                messages += [exchange.question, exchange.answer]
            }
            pendingQuestion = nil
        } catch {
            restore(text, to: sentFrom?.id, shown: isShowing(sentFrom, since: request))
            if !(error is CancellationError), isShowing(sentFrom, since: request) {
                session.report(.init(assistant: error))
            }
        }
    }

    // MARK: - Sessions

    /// Swaps the session on screen, keeping what was typed in each one.
    private func show(_ chosen: Conversation?, messages loaded: [ChatMessage]) {
        drafts[conversation?.id] = draft
        generation += 1
        asksToResume = false
        conversation = chosen
        messages = loaded
        draft = drafts[chosen?.id] ?? ""
        pendingQuestion = chosen.flatMap { unanswered[$0.id] }
    }

    /// Whether the session a question was sent from is still, or again, on screen.
    private func isShowing(_ sentFrom: Conversation?, since request: Int) -> Bool {
        request == generation || (sentFrom != nil && conversation?.id == sentFrom?.id)
    }

    /// The newest copy of a session, which may have been compacted while waiting.
    private func conversation(for sentFrom: Conversation?) -> Conversation? {
        guard let sentFrom, conversation?.id == sentFrom.id else { return sentFrom }
        return conversation
    }

    /// Gives the text of a failed question back to the field of its session.
    private func restore(_ text: String, to id: UUID?, shown: Bool) {
        if shown {
            pendingQuestion = nil
            if draft.isEmpty { draft = text }
        } else if drafts[id, default: ""].isEmpty {
            drafts[id] = text
        }
    }

    private func index(_ exchange: SendMessageUseCase.Exchange) {
        indexing = Task { [weak self, assistant, previous = indexing] in
            await previous?.value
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
