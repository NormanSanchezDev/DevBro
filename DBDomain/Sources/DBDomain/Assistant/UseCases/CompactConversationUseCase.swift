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
    private let batch: Int

    public init(
        conversations: any ConversationRepository,
        assistant: any ChatAssistantRepository,
        trigger: Int = 10,
        kept: Int = 4,
        batch: Int = 8
    ) {
        self.conversations = conversations
        self.assistant = assistant
        self.trigger = trigger
        self.kept = kept
        self.batch = batch
    }

    /// Each run folds a bounded batch, so a backlog left by failed runs never exceeds the
    /// window of the model that summarizes it.
    ///
    /// - Returns: The conversation, updated when it was long enough to compact.
    public func execute(_ conversation: Conversation) async throws -> Conversation {
        let pending = try await conversations.messages(conversationID: conversation.id)
            .dropFirst(conversation.summarizedCount)
        guard pending.count > trigger else { return conversation }
        let older = Array(pending.dropLast(kept).prefix(batch))
        var updated = conversation
        updated.summary = try await assistant.summarize(previous: conversation.summary, messages: older)
        updated.summarizedCount += older.count
        try await conversations.save(updated, appending: [])
        return updated
    }
}
