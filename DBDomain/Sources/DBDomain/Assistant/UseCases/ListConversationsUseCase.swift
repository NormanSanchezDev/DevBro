//
//  ListConversationsUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

public struct ListConversationsUseCase: Sendable {
    private let repository: any ConversationRepository

    public init(repository: any ConversationRepository) {
        self.repository = repository
    }

    public func execute(ownerID: UUID) async throws -> [Conversation] {
        try await repository.conversations(ownerID: ownerID)
    }
}
