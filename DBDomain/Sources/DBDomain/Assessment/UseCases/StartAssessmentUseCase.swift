//
//  StartAssessmentUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Loads the bank and resumes the given session, or starts a new one when the session
/// belongs to another bank version or cannot be rebuilt.
public struct StartAssessmentUseCase: Sendable {
    private let repository: any QuestionBankRepository

    public init(repository: any QuestionBankRepository) {
        self.repository = repository
    }

    public func execute(
        resuming session: AssessmentSession?,
        language: String
    ) async throws -> (session: AssessmentSession, bank: QuestionBank) {
        let bank = try await repository.bank(language: language)
        guard bank.isValid else { throw AssessmentError.invalidBank }
        if let session, isRecoverable(session, with: bank) {
            return (session, bank)
        }
        return (AssessmentSession(bankVersion: bank.version, seed: .random(in: .min ... .max)), bank)
    }

    private func isRecoverable(_ session: AssessmentSession, with bank: QuestionBank) -> Bool {
        session.bankVersion == bank.version &&
        Set(session.answers.map(\.questionID)).count == session.answers.count &&
        session.answers.allSatisfy { answer in
            guard let question = bank.question(id: answer.questionID) else { return false }
            return !answer.optionIDs.isEmpty && answer.optionIDs.isSubset(of: question.options.map(\.id))
        }
    }
}
