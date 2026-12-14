//
//  CompleteLevelUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation

/// Records a guided level once every challenge of its guide has been solved.
public struct CompleteLevelUseCase: Sendable {
    private let progress: any LevelProgressRepository

    public init(progress: any LevelProgressRepository) {
        self.progress = progress
    }

    /// Returns `false`, saving nothing, while a challenge is unsolved.
    public func execute(
        _ level: CourseLevel,
        solved: Set<String>,
        userID: UUID,
        now: Date = .now
    ) async throws -> Bool {
        guard let guide = level.guide, solved.isSuperset(of: guide.challenges.map(\.id)) else { return false }
        try await progress.recordCompletion(of: level, userID: userID, at: now)
        return true
    }
}
