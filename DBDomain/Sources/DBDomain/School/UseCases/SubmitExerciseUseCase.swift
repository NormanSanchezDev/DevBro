//
//  SubmitExerciseUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation

/// Corrects an exercise and records the level when it is passed.
public struct SubmitExerciseUseCase: Sendable {
    private let progress: any LevelProgressRepository

    public init(progress: any LevelProgressRepository) {
        self.progress = progress
    }

    /// Repeating a completed level keeps its first completion.
    public func execute(
        _ answer: ExerciseAnswer,
        for lesson: Lesson,
        userID: UUID,
        now: Date = .now
    ) async throws -> ExerciseOutcome {
        let outcome = ExerciseEvaluator.evaluate(answer, for: lesson.exercise)
        guard outcome.isPassed else { return outcome }
        try await progress.recordCompletion(of: lesson.level, userID: userID, at: now)
        return outcome
    }
}
