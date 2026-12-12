//
//  QuizQuestion.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// The structured shape the model fills in for one assessment question.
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

/// The set of questions requested from the model in one response.
@Generable
struct OnboardingQuestionBatch {
    @Guide(description: "Five distinctly titled programming fundamentals questions", .count(5))
    var questions: [QuizQuestion]
}

/// A generated question for DevBro's initial learning assessment.
///
/// Get them from ``BroIntelligenceCore/generateOnboardingQuestions(language:)``. The
/// content comes from the model, so check ``correctIndex`` before using it.
///
/// ## Example
///
/// ```swift
/// for question in questions where question.options.indices.contains(question.correctIndex) {
///     print(question.title, question.options[question.correctIndex])
/// }
/// ```
public struct GeneratedAssessmentQuestion: Sendable {
    /// The question itself.
    public let title: String
    /// The task, explained without giving the answer away.
    public let description: String
    /// A Swift snippet needed to answer, when there is one.
    public let swiftCode: String?
    /// The possible answers.
    public let options: [String]
    /// The zero-based position of the right answer in ``options``.
    public let correctIndex: Int

    init(_ question: QuizQuestion) {
        title = question.question
        description = question.description
        swiftCode = question.swiftCode
        options = question.answers
        correctIndex = question.correctAnswer
    }
}
