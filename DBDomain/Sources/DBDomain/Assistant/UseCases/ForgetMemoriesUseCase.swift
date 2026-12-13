//
//  ForgetMemoriesUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Erases what the assistant remembers about an account. Its conversations stay.
public struct ForgetMemoriesUseCase: Sendable {
    private let repository: any MemoryRepository

    public init(repository: any MemoryRepository) {
        self.repository = repository
    }

    public func execute(ownerID: UUID) async throws {
        try await repository.deleteMemories(ownerID: ownerID)
    }
}
