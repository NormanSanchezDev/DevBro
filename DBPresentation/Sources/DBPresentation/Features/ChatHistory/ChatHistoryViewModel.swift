//
//  ChatHistoryViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Foundation
import Observation

@MainActor
@Observable
final class ChatHistoryViewModel {
    let uiState = ChatHistoryUI()
    var query = ""
    private(set) var conversations: [Conversation] = []
    private(set) var loaded = false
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

    // MARK: - Actions
    func search() async {
        let requested = query
        do {
            let found = try await assistant.search.execute(query: requested, ownerID: user.id)
            guard requested == query, !Task.isCancelled else { return }
            conversations = found
            loaded = true
        } catch is CancellationError {
            return
        } catch {
            session.report(.storageFailed)
        }
    }

    func delete(_ conversation: Conversation) async {
        do {
            try await assistant.delete.execute(conversationID: conversation.id)
            conversations.removeAll { $0.id == conversation.id }
        } catch {
            session.report(.storageFailed)
        }
    }

    func choose(_ conversation: Conversation) {
        router.resume(conversation.id)
    }
}
