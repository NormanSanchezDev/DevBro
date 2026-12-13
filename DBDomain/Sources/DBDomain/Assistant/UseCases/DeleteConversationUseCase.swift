//
//  DeleteConversationUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

public struct DeleteConversationUseCase: Sendable {
    private let repository: any ConversationRepository

    public init(repository: any ConversationRepository) {
        self.repository = repository
    }

    public func execute(conversationID: UUID) async throws {
        try await repository.delete(conversationID: conversationID)
    }
}
