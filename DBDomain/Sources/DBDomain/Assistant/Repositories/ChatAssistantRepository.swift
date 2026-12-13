//
//  ChatAssistantRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// The model behind the assistant. Failures are thrown as ``AssistantError``.
public protocol ChatAssistantRepository: Sendable {
    func reply(to message: String, context: AssistantContext) async throws -> String
    /// Folds older messages into the previous summary.
    func summarize(previous: String?, messages: [ChatMessage]) async throws -> String
    /// Extracts what is worth remembering from one exchange.
    func memory(question: String, answer: String) async throws -> MemoryDraft
}
