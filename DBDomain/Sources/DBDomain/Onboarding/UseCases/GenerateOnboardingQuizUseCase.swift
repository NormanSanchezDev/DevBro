///
/// GenerateOnboardingQuizUseCase.swift

import Foundation
import DBShared

public struct GenerateOnboardingQuizUseCase: Sendable {
    private let repository: any OnboardingQuizRepository

    public init(repository: any OnboardingQuizRepository) {
        self.repository = repository
    }

    public func execute(language: String) async throws -> QuizAssessment {
        try await QuizAssessment(questions: repository.generate(language: language))
    }
}
