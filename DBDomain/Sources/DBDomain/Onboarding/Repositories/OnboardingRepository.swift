///
/// OnboardingRepository.swift

import Foundation

public protocol OnboardingRepository: Sendable {
    func load() async throws -> OnboardingProgress
    func save(_ progress: OnboardingProgress) async throws
}
