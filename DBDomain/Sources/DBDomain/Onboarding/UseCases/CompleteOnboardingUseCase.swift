///
/// CompleteOnboardingUseCase.swift

import Foundation
import DBShared

public struct CompleteOnboardingUseCase: Sendable {
    private let repository: any OnboardingRepository

    public init(repository: any OnboardingRepository) {
        self.repository = repository
    }

    public func execute(_ progress: OnboardingProgress, for userID: UUID) async throws -> OnboardingProgress {
        var result = progress
        result.hasAuthenticated = true
        if result.pendingUserID == userID {
            if !result.completions.keys.contains(userID) {
                result.completions.updateValue(result.assessment?.level, forKey: userID)
            }
            result.resetDraft()
        }
        try await repository.save(result)
        return result
    }
}
