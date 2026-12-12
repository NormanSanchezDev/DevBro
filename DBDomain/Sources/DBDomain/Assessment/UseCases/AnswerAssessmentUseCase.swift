//
//  AnswerAssessmentUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Grades the answer to the current question and returns the updated session. A question is
/// answered correctly only when the selection is exactly its correct options.
public struct AnswerAssessmentUseCase: Sendable {
    public init() {}

    public func execute(
        optionIDs: Set<String>,
        session: AssessmentSession,
        bank: QuestionBank
    ) throws -> AssessmentSession {
        guard let question = AdaptiveAssessment.nextQuestion(for: session, in: bank),
              !optionIDs.isEmpty,
              optionIDs.isSubset(of: question.options.map(\.id)),
              question.allowsMultipleSelection || optionIDs.count == 1 else {
            throw AssessmentError.invalidAnswer
        }
        var updated = session
        updated.answers.append(
            .init(
                questionID: question.id,
                optionIDs: optionIDs,
                area: question.area,
                difficulty: question.difficulty,
                topic: question.topic,
                isCorrect: optionIDs == question.correctOptionIDs
            )
        )
        return updated
    }
}
