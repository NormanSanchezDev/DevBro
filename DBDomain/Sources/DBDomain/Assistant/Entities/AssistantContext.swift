//
//  AssistantContext.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// What the assistant knows when it answers: the recent messages, the summary of the
/// older ones and the memories recalled from other conversations.
public struct AssistantContext: Sendable, Equatable {
    public let messages: [ChatMessage]
    public let summary: String?
    public let memories: [String]

    public init(messages: [ChatMessage] = [], summary: String? = nil, memories: [String] = []) {
        self.messages = messages
        self.summary = summary
        self.memories = memories
    }
}
