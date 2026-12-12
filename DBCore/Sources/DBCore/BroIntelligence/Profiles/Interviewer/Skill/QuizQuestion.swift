//
//  QuizQuestion.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

@Generable
struct QuizQuestion {

    @Guide(description: "Clear technical question")
    var question: String

    @Guide(description: "Description that explains the task without revealing the answer")
    var description: String

    @Guide(description: "Optional Swift source code needed to answer")
    var swiftCode: String?

    @Guide(description: "Four distinct possible answers", .count(4))
    var answers: [String]

    @Guide(description: "Zero-based index of the correct answer", .range(0...3))
    var correctAnswer: Int

    @Guide(description: "Explanation of the correct answer")
    var explanation: String
}

@Generable
struct OnboardingQuestionBatch {
    @Guide(description: "Five distinctly titled programming fundamentals questions", .count(5))
    var questions: [QuizQuestion]
}

/// A generated question for DevBro's initial learning assessment.
public struct GeneratedAssessmentQuestion: Sendable {
    public let title: String
    public let description: String
    public let swiftCode: String?
    public let options: [String]
    public let correctIndex: Int

    init(_ question: QuizQuestion) {
        title = question.question
        description = question.description
        swiftCode = question.swiftCode
        options = question.answers
        correctIndex = question.correctAnswer
    }
}
