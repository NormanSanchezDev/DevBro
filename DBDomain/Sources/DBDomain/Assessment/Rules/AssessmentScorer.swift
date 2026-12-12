//
//  AssessmentScorer.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Turns graded answers into a result. It is the only source of scores.
///
/// A dimension score is the share of earned weight, where each answer weighs its
/// difficulty times the area's contribution. The overall score weighs the evaluated
/// dimensions only.
public enum AssessmentScorer {

    public static func result(
        for session: AssessmentSession,
        completedAt: Date
    ) -> AssessmentResult {
        let answers = session.answers
        let dimensions = dimensionScores(answers)
        let overall = overallScore(dimensions)
        return AssessmentResult(
            assessmentID: session.id,
            assessmentVersion: session.bankVersion,
            estimatedLevel: SeniorityClassifier.level(dimensions: dimensions, overall: overall, answers: answers),
            overallScore: overall,
            confidence: confidence(answers.count),
            completedAt: completedAt,
            dimensions: dimensions,
            knowledgeAreas: areaScores(answers),
            recommendedLearningTopics: missedTopics(answers)
        )
    }

    static func dimensionScores(_ answers: [AssessmentAnswer]) -> [AssessmentDimension: Int] {
        var scores: [AssessmentDimension: Int] = [:]
        for dimension in AssessmentDimension.allCases {
            let contributions = AssessmentRules.contributions(to: dimension)
            scores[dimension] = percentage(answers) { contributions[$0.area] ?? 0 }
        }
        return scores
    }

    static func overallScore(_ dimensions: [AssessmentDimension: Int]) -> Int {
        let total = dimensions.keys.reduce(0) { $0 + AssessmentRules.weight(of: $1) }
        guard total > 0 else { return 0 }
        let earned = dimensions.reduce(0) { $0 + Double($1.value) * AssessmentRules.weight(of: $1.key) }
        return Int((earned / total).rounded())
    }

    private static func areaScores(_ answers: [AssessmentAnswer]) -> [KnowledgeAreaScore] {
        KnowledgeArea.allCases.map { area in
            let evidence = answers.filter { $0.area == area }
            return KnowledgeAreaScore(
                area: area,
                answered: evidence.count,
                correct: evidence.filter(\.isCorrect).count,
                score: percentage(evidence) { _ in 1 }
            )
        }
    }

    private static func percentage(
        _ answers: [AssessmentAnswer],
        factor: (AssessmentAnswer) -> Double
    ) -> Int? {
        var earned = 0.0
        var possible = 0.0
        for answer in answers {
            let weight = AssessmentRules.weight(of: answer.difficulty) * factor(answer)
            possible += weight
            if answer.isCorrect { earned += weight }
        }
        guard possible > 0 else { return nil }
        return Int((earned / possible * 100).rounded())
    }

    private static func confidence(_ count: Int) -> AssessmentConfidence {
        if count >= AssessmentRules.highConfidenceAnswers { return .high }
        return count >= AssessmentRules.mediumConfidenceAnswers ? .medium : .low
    }

    private static func missedTopics(_ answers: [AssessmentAnswer]) -> [String] {
        var seen = Set<String>()
        return answers.filter { !$0.isCorrect && seen.insert($0.topic).inserted }.map(\.topic)
    }
}
