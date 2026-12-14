//
//  ExerciseOutcome.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The deterministic correction of an exercise.
public struct ExerciseOutcome: Hashable, Sendable {
    public let isPassed: Bool
    /// The steps, items or questions answered wrong.
    public let wrongIDs: Set<String>

    public init(isPassed: Bool, wrongIDs: Set<String>) {
        self.isPassed = isPassed
        self.wrongIDs = wrongIDs
    }
}
