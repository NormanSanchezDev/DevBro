//
//  AnswerAssessmentUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Grades the answer to the current question and returns the updated session.
public struct AnswerAssessmentUseCase: Sendable {
    public init() {}

    public func execute(
        optionID: String,
        session: AssessmentSession,
        bank: QuestionBank
    ) throws -> AssessmentSession {
        guard let question = AdaptiveAssessment.nextQuestion(for: session, in: bank),
              question.options.contains(where: { $0.id == optionID }) else {
            throw AssessmentError.invalidAnswer
        }
        var updated = session
        updated.answers.append(
            .init(
                questionID: question.id,
                optionID: optionID,
                area: question.area,
                difficulty: question.difficulty,
                topic: question.topic,
                isCorrect: optionID == question.correctOptionID
            )
        )
        return updated
    }
}
