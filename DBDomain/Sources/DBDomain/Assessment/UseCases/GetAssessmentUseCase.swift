//
//  GetAssessmentUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Reads completed assessments, from the device first.
public struct GetAssessmentUseCase: Sendable {
    private let repository: any AssessmentRepository
    private let remote: any AssessmentRemoteRepository

    public init(repository: any AssessmentRepository, remote: any AssessmentRemoteRepository) {
        self.repository = repository
        self.remote = remote
    }

    public func execute(id: UUID) async throws -> AssessmentRecord? {
        try await repository.records().first { $0.id == id }
    }

    /// The most recent assessment of an account. When the device has none, the account's
    /// copy is downloaded and cached.
    public func latest(for userID: UUID) async throws -> AssessmentRecord? {
        let owned = try await repository.records()
            .filter { $0.ownerID == userID }
            .max { $0.result.completedAt < $1.result.completedAt }
        if let owned { return owned }
        guard var downloaded = try await remote.latest(for: userID) else { return nil }
        downloaded.ownerID = userID
        downloaded.syncStatus = .synced
        try await repository.upsert(downloaded)
        return downloaded
    }
}
