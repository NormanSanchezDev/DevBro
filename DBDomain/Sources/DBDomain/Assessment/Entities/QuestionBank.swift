//
//  QuestionBank.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// The reviewed questions available for one version of the assessment, in one language.
public struct QuestionBank: Sendable, Equatable {
    public let version: String
    public let questions: [AssessmentQuestion]

    public init(version: String, questions: [AssessmentQuestion]) {
        self.version = version
        self.questions = questions
    }

    /// Whether every area holds enough distinct, valid questions for the longest path.
    public var isValid: Bool {
        !version.isEmpty &&
        questions.allSatisfy(\.isValid) &&
        Set(questions.map(\.id)).count == questions.count &&
        KnowledgeArea.allCases.allSatisfy { area in
            questions.filter { $0.area == area }.count >= AssessmentRules.minimumQuestionsPerArea
        }
    }

    public func question(id: String) -> AssessmentQuestion? {
        questions.first { $0.id == id }
    }
}
