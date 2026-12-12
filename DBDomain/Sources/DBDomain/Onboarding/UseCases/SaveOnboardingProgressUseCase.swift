///
/// SaveOnboardingProgressUseCase.swift
///


import Foundation
import DBShared

public struct SaveOnboardingProgressUseCase: Sendable {
    private let repository: any OnboardingRepository

    public init(repository: any OnboardingRepository) {
        self.repository = repository
    }

    public func execute(_ progress: OnboardingProgress) async throws {
        try await repository.save(progress)
    }
}
