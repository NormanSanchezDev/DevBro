//
//  StartQuizUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Picks the questions of a practice round: unseen ones first, then those closest to the
/// person's level, in a random order between equals.
public struct StartQuizUseCase: Sendable {
    private let bank: any QuestionBankRepository
    private let repository: any QuizRepository
    private let shuffle: @Sendable ([AssessmentQuestion]) -> [AssessmentQuestion]

    public init(
        bank: any QuestionBankRepository,
        repository: any QuizRepository,
        shuffle: @escaping @Sendable ([AssessmentQuestion]) -> [AssessmentQuestion] = { $0.shuffled() }
    ) {
        self.bank = bank
        self.repository = repository
        self.shuffle = shuffle
    }

    public func execute(
        area: KnowledgeArea,
        ownerID: UUID,
        level: DeveloperKnowledgeLevel?,
        language: String
    ) async throws -> PracticeQuiz {
        let questions = try await bank.bank(language: language).questions.filter { $0.area == area }
        guard !questions.isEmpty else { throw AssessmentError.bankUnavailable }
        let seen = Set(try await repository.attempts(ownerID: ownerID).flatMap(\.questionIDs))
        let target = PracticeRules.difficulty(for: level).rawValue
        let priority: (AssessmentQuestion) -> Int = { question in
            (seen.contains(question.id) ? QuestionDifficulty.allCases.count : 0)
                + abs(question.difficulty.rawValue - target)
        }
        let ordered = shuffle(questions).enumerated().sorted {
            (priority($0.element), $0.offset) < (priority($1.element), $1.offset)
        }
        return PracticeQuiz(area: area, questions: ordered.prefix(PracticeRules.questionsPerQuiz).map(\.element))
    }
}
