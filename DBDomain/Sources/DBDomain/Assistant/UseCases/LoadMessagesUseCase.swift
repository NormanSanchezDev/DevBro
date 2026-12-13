//
//  LoadMessagesUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

public struct LoadMessagesUseCase: Sendable {
    private let repository: any ConversationRepository

    public init(repository: any ConversationRepository) {
        self.repository = repository
    }

    public func execute(conversationID: UUID) async throws -> [ChatMessage] {
        try await repository.messages(conversationID: conversationID)
    }
}
