//
//  OnboardingRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation
import DBDomain
import DBShared

public struct OnboardingRepositoryImpl: OnboardingRepository {
    private struct Snapshot: Codable {
        let version: Int
        var progress: OnboardingProgress
    }

    private let source: any OnboardingLocalDataSource

    public init(source: any OnboardingLocalDataSource) { self.source = source }

    public func load() async throws -> OnboardingProgress {
        guard let data = try await source.read(),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data),
              snapshot.version == 1 else { return .init() }
        var progress = snapshot.progress
        if progress.assessment?.isValid == false || (progress.step == .result && progress.assessment?.level == nil) {
            progress.assessment = nil
            progress.step = .quiz
        }
        return progress
    }

    public func save(_ progress: OnboardingProgress) async throws {
        try await source.write(JSONEncoder().encode(Snapshot(version: 1, progress: progress)))
    }
}
