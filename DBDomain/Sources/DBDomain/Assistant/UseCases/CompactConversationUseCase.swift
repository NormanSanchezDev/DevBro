//
//  CompactConversationUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// Folds the older messages of a long conversation into its summary, so the context sent
/// to the model stays small.
public struct CompactConversationUseCase: Sendable {
    private let conversations: any ConversationRepository
    private let assistant: any ChatAssistantRepository
    private let trigger: Int
    private let kept: Int

    public init(
        conversations: any ConversationRepository,
        assistant: any ChatAssistantRepository,
        trigger: Int = 10,
        kept: Int = 4
    ) {
        self.conversations = conversations
        self.assistant = assistant
        self.trigger = trigger
        self.kept = kept
    }

    /// - Returns: The conversation, updated when it was long enough to compact.
    public func execute(_ conversation: Conversation) async throws -> Conversation {
        let pending = try await conversations.messages(conversationID: conversation.id)
            .dropFirst(conversation.summarizedCount)
        guard pending.count > trigger else { return conversation }
        let older = Array(pending.dropLast(kept))
        var updated = conversation
        updated.summary = try await assistant.summarize(previous: conversation.summary, messages: older)
        updated.summarizedCount += older.count
        try await conversations.save(updated, appending: [])
        return updated
    }
}
