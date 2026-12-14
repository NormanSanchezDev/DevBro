//
//  SyncLevelProgressUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation

/// Uploads the pending completions of an account and brings the ones made elsewhere. Every
/// operation is safe to repeat.
public struct SyncLevelProgressUseCase: Sendable {
    private let repository: any LevelProgressRepository
    private let remote: any LevelProgressRemoteRepository

    public init(repository: any LevelProgressRepository, remote: any LevelProgressRemoteRepository) {
        self.repository = repository
        self.remote = remote
    }

    /// - Returns: Whether nothing is left pending for this account.
    @discardableResult
    public func execute(for userID: UUID) async throws -> Bool {
        var complete = true
        let local = try await repository.records().filter { $0.userID == userID }
        for var record in local where record.syncStatus == .pending {
            do {
                try await remote.submit(record)
                record.syncStatus = .synced
                try await repository.upsert(record)
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                complete = false
            }
        }
        let known = Set(local.map(\.levelID))
        for record in try await remote.all(for: userID) where !known.contains(record.levelID) {
            try await repository.upsert(record)
        }
        return complete
    }
}
