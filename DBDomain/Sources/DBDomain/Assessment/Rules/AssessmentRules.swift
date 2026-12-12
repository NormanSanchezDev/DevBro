//
//  AssessmentRules.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Every configurable number of the assessment. The thresholds are provisional until
/// they are calibrated with real attempts.
public enum AssessmentRules {
    public static let questionsPerAreaInPhase = 2
    public static let minimumQuestionsPerArea = 4

    public static let foundationsStopCorrect = 2
    public static let designStopRatio = 0.4

    public static let strengthScore = 70
    public static let improvementScore = 60

    public static let highConfidenceAnswers = 28
    public static let mediumConfidenceAnswers = 16

    public static func areas(in phase: AssessmentPhase) -> [KnowledgeArea] {
        switch phase {
        case .foundations:
            [.programmingFundamentals, .dataStructuresAndAlgorithms, .objectOrientedProgramming, .programmingParadigms]
        case .softwareDesign:
            [.designPrinciples, .designPatterns, .softwareArchitecture, .testingAndQuality]
        case .advancedEngineering:
            [.concurrency, .dataStructuresAndAlgorithms, .dataAndPersistence, .softwareArchitecture]
        case .engineeringJudgment:
            [.systemsDesign, .engineeringPractices]
        }
    }

    public static func baseDifficulty(of phase: AssessmentPhase) -> QuestionDifficulty {
        switch phase {
        case .foundations: .introductory
        case .softwareDesign, .advancedEngineering: .intermediate
        case .engineeringJudgment: .advanced
        }
    }

    public static func length(of phase: AssessmentPhase) -> Int {
        areas(in: phase).count * questionsPerAreaInPhase
    }

    public static var maximumLength: Int {
        AssessmentPhase.allCases.reduce(0) { $0 + length(of: $1) }
    }

    public static func weight(of difficulty: QuestionDifficulty) -> Double {
        Double(difficulty.rawValue)
    }

    public static func weight(of dimension: AssessmentDimension) -> Double {
        switch dimension {
        case .fundamentals, .softwareDesign: 20
        case .problemSolving, .architecture: 25
        case .engineeringJudgment: 10
        }
    }

    /// How much each knowledge area contributes to a dimension.
    public static func contributions(to dimension: AssessmentDimension) -> [KnowledgeArea: Double] {
        switch dimension {
        case .fundamentals:
            [.programmingFundamentals: 1, .objectOrientedProgramming: 1, .programmingParadigms: 1,
             .dataStructuresAndAlgorithms: 0.5]
        case .problemSolving:
            [.dataStructuresAndAlgorithms: 1, .programmingFundamentals: 0.5, .concurrency: 0.5,
             .testingAndQuality: 0.5]
        case .softwareDesign:
            [.designPrinciples: 1, .designPatterns: 1, .objectOrientedProgramming: 0.5, .testingAndQuality: 0.5]
        case .architecture:
            [.softwareArchitecture: 1, .systemsDesign: 1, .dataAndPersistence: 1, .concurrency: 0.5]
        case .engineeringJudgment:
            [.engineeringPractices: 1, .systemsDesign: 0.5]
        }
    }
}
