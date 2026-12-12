///
/// OnboardingRepository.swift

import Foundation
import DBShared

public protocol OnboardingRepository: Sendable {
    func load() async throws -> OnboardingProgress
    func save(_ progress: OnboardingProgress) async throws
}

public protocol OnboardingQuizRepository: Sendable {
    func generate(language: String) async throws -> [AssessmentQuestion]
}
