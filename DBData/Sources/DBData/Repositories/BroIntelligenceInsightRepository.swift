//
//  BroIntelligenceInsightRepository.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBCore
import DBDomain

/// Asks the on-device model to word a result that was already scored.
public struct BroIntelligenceInsightRepository: AssessmentInsightRepository {
    private let core: BroIntelligenceCore

    public init(core: BroIntelligenceCore) { self.core = core }

    public func explain(_ result: AssessmentResult, language: String) async throws -> String {
        try await core.explainAssessment(
            Self.summary(of: result),
            language: language.hasPrefix("es") ? "Spanish" : "English"
        )
    }

    static func summary(of result: AssessmentResult) -> String {
        func list(_ areas: [KnowledgeArea]) -> String {
            areas.isEmpty ? "none" : areas.map(\.rawValue).joined(separator: ", ")
        }
        return """
        Estimated level: \(result.estimatedLevel.rawValue)
        Overall score: \(result.overallScore) of 100
        Strengths: \(list(result.strengths))
        To improve: \(list(result.improvementAreas))
        Not evaluated: \(list(result.unevaluatedAreas))
        """
    }
}
