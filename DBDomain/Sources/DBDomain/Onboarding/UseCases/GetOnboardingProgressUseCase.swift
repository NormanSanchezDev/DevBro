///
/// GetOnboardingProgressUseCase.swift
///

import Foundation

public struct GetOnboardingProgressUseCase: Sendable {
    private let repository: any OnboardingRepository

    public init(repository: any OnboardingRepository) {
        self.repository = repository
    }

    public func execute() async throws -> OnboardingProgress {
        try await repository.load()
    }
}
