//
//  AssessmentRemoteRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Foundation

public struct AssessmentRemoteRepositoryImpl: AssessmentRemoteRepository {
    enum SubmissionError: Error {
        case unverified
    }

    private let source: any AssessmentRemoteDataSource

    public init(source: any AssessmentRemoteDataSource) { self.source = source }

    public func submit(_ record: AssessmentRecord, for userID: UUID) async throws {
        try await source.insert(AssessmentRow(record: record, userID: userID))
        guard try await source.row(id: record.id)?.userID == userID else {
            throw SubmissionError.unverified
        }
    }

    public func latest(for userID: UUID) async throws -> AssessmentRecord? {
        try await source.latest(userID: userID)?.record
    }
}
