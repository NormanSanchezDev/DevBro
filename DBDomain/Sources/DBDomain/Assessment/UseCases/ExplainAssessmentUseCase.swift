//
//  ExplainAssessmentUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Adds a personalized explanation to a stored assessment, generating it at most once.
public struct ExplainAssessmentUseCase: Sendable {
    private let repository: any AssessmentRepository
    private let insight: any AssessmentInsightRepository

    public init(repository: any AssessmentRepository, insight: any AssessmentInsightRepository) {
        self.repository = repository
        self.insight = insight
    }

    public func execute(id: UUID, language: String) async throws -> AssessmentRecord? {
        guard let record = try await repository.records().first(where: { $0.id == id }) else { return nil }
        guard record.result.insight == nil else { return record }
        let text = try await insight.explain(record.result, language: language)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty,
              var current = try await repository.records().first(where: { $0.id == id }) else { return record }
        current.result.insight = text
        try await repository.upsert(current)
        return current
    }
}
