//
//  AssistantContext.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// What the assistant knows when it answers: the recent messages, the summary of the
/// older ones, the excerpts of them that relate to the message and the memories recalled
/// from other conversations.
public struct AssistantContext: Sendable, Equatable {
    public let messages: [ChatMessage]
    public let summary: String?
    public let excerpts: [String]
    public let memories: [String]

    public init(
        messages: [ChatMessage] = [], summary: String? = nil, excerpts: [String] = [], memories: [String] = []
    ) {
        self.messages = messages
        self.summary = summary
        self.excerpts = excerpts
        self.memories = memories
    }
}
