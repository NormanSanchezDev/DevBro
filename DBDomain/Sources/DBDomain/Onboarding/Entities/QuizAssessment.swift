//
//  QuizAssessment.swift
//  DBShared
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public struct QuizAssessment: Codable, Sendable, Equatable {
    public let questions: [AssessmentQuestion]
    public private(set) var answers: [Int] = []

    public init(questions: [AssessmentQuestion]) throws {
        guard questions.count == 5, questions.allSatisfy(\.isValid),
              Set(questions.map { $0.title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }).count == 5 else {
            throw AssessmentError.invalidQuestions
        }
        self.questions = questions
    }

    public var isValid: Bool {
        (try? Self(questions: questions)) != nil &&
        answers.count <= questions.count &&
        zip(questions, answers).allSatisfy { question, answer in question.options.indices.contains(answer) }
    }

    public mutating func answer(_ option: Int, at index: Int) {
        guard index == answers.count, questions.indices.contains(index),
              questions[index].options.indices.contains(option) else { return }
        answers.append(option)
    }

    public var level: LearningLevel? {
        guard answers.count == questions.count, isValid else { return nil }
        let correct = zip(questions, answers).count { $0.correctIndex == $1 }
        switch correct {
        case 0...1: return .start
        case 2...3: return .foundations
        default: return .appliedPractice
        }
    }
}
