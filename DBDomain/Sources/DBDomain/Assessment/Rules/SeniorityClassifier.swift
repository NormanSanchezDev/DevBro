//
//  SeniorityClassifier.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Assigns a level from minimum evidence per dimension, never from the overall score alone.
///
/// | Level | Requirements |
/// |---|---|
/// | junior | fundamentals ≥ 50, overall ≥ 35 |
/// | midLevel | junior, fundamentals ≥ 65, design ≥ 55, problem solving ≥ 50, overall ≥ 55, 4 correct above introductory, 16 answers |
/// | senior | midLevel, architecture ≥ 70, judgment ≥ 60, design ≥ 70, overall ≥ 75, 6 advanced correct, 28 answers |
/// | beginner | everything else |
public enum SeniorityClassifier {

    public static func level(
        dimensions: [AssessmentDimension: Int],
        overall: Int,
        answers: [AssessmentAnswer]
    ) -> DeveloperKnowledgeLevel {
        func reaches(_ dimension: AssessmentDimension, _ minimum: Int) -> Bool {
            (dimensions[dimension] ?? -1) >= minimum
        }
        let correct = answers.filter(\.isCorrect)

        guard reaches(.fundamentals, 50), overall >= 35 else { return .beginner }
        guard reaches(.fundamentals, 65), reaches(.softwareDesign, 55), reaches(.problemSolving, 50),
              overall >= 55, correct.filter({ $0.difficulty > .introductory }).count >= 4,
              answers.count >= 16 else { return .junior }
        guard reaches(.architecture, 70), reaches(.engineeringJudgment, 60), reaches(.softwareDesign, 70),
              overall >= 75, correct.filter({ $0.difficulty == .advanced }).count >= 6,
              answers.count >= AssessmentRules.maximumLength else { return .midLevel }
        return .senior
    }
}
