//
//  SyncAssessmentsUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Associates completed assessments with an account and uploads them. Every operation is
/// safe to repeat.
public struct SyncAssessmentsUseCase: Sendable {
    private let repository: any AssessmentRepository
    private let remote: any AssessmentRemoteRepository

    public init(repository: any AssessmentRepository, remote: any AssessmentRemoteRepository) {
        self.repository = repository
        self.remote = remote
    }

    /// Keeps a not yet uploaded assessment for the account being registered, so another
    /// account signing in on the device does not receive it.
    public func reserve(_ assessmentID: UUID, for userID: UUID) async throws {
        guard var record = try await repository.records().first(where: { $0.id == assessmentID }),
              record.syncStatus == .pending, record.ownerID != userID else { return }
        record.ownerID = userID
        try await repository.upsert(record)
    }

    /// Claims the unowned assessments for the account and uploads the pending ones.
    ///
    /// - Returns: Whether nothing is left pending for this account.
    @discardableResult
    public func execute(for userID: UUID) async throws -> Bool {
        var complete = true
        for var record in try await repository.records() {
            guard record.syncStatus == .pending, record.ownerID ?? userID == userID else { continue }
            if record.ownerID == nil {
                record.ownerID = userID
                try await repository.upsert(record)
            }
            do {
                try await remote.submit(record, for: userID)
                record.syncStatus = .synced
                try await repository.upsert(record)
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                complete = false
            }
        }
        return complete
    }
}
