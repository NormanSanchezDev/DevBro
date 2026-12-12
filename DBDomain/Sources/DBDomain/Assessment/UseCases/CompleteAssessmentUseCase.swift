//
//  CompleteAssessmentUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Scores a finished session and stores it locally. Running it again for the same session
/// returns the stored record.
public struct CompleteAssessmentUseCase: Sendable {
    private let repository: any AssessmentRepository

    public init(repository: any AssessmentRepository) {
        self.repository = repository
    }

    public func execute(_ session: AssessmentSession, now: Date = .now) async throws -> AssessmentRecord {
        if let stored = try await repository.records().first(where: { $0.id == session.id }) {
            return stored
        }
        guard session.isFinished else { throw AssessmentError.incomplete }
        let record = AssessmentRecord(
            result: AssessmentScorer.result(for: session, completedAt: now),
            answers: session.answers
        )
        try await repository.upsert(record)
        return record
    }
}
