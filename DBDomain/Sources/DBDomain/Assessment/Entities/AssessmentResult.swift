//
//  AssessmentResult.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// The outcome of a completed assessment.
///
/// A dimension missing from ``dimensions`` and an area with a `nil` score were not
/// evaluated; they are never reported as low scores.
public struct AssessmentResult: Codable, Sendable, Equatable {
    public let assessmentID: UUID
    public let assessmentVersion: String
    public let estimatedLevel: DeveloperKnowledgeLevel
    public let overallScore: Int
    public let confidence: AssessmentConfidence
    public let completedAt: Date
    public let dimensions: [AssessmentDimension: Int]
    public let knowledgeAreas: [KnowledgeAreaScore]
    public let recommendedLearningTopics: [String]
    public var insight: String?

    public init(
        assessmentID: UUID,
        assessmentVersion: String,
        estimatedLevel: DeveloperKnowledgeLevel,
        overallScore: Int,
        confidence: AssessmentConfidence,
        completedAt: Date,
        dimensions: [AssessmentDimension: Int],
        knowledgeAreas: [KnowledgeAreaScore],
        recommendedLearningTopics: [String],
        insight: String? = nil
    ) {
        self.assessmentID = assessmentID
        self.assessmentVersion = assessmentVersion
        self.estimatedLevel = estimatedLevel
        self.overallScore = overallScore
        self.confidence = confidence
        self.completedAt = completedAt
        self.dimensions = dimensions
        self.knowledgeAreas = knowledgeAreas
        self.recommendedLearningTopics = recommendedLearningTopics
        self.insight = insight
    }

    public var strengths: [KnowledgeArea] {
        knowledgeAreas
            .filter { ($0.score ?? 0) >= AssessmentRules.strengthScore }
            .map(\.area)
    }

    public var improvementAreas: [KnowledgeArea] {
        knowledgeAreas
            .filter { $0.score.map { $0 < AssessmentRules.improvementScore } ?? false }
            .map(\.area)
    }

    public var unevaluatedAreas: [KnowledgeArea] {
        knowledgeAreas.filter { $0.score == nil }.map(\.area)
    }
}
