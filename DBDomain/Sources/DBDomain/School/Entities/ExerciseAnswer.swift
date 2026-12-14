//
//  ExerciseAnswer.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// What the person answered to an ``Exercise``.
public enum ExerciseAnswer: Hashable, Sendable {
    /// Step identifiers in the chosen order.
    case order([String])
    /// The chosen category of each item.
    case classify([String: String])
    /// The chosen option of each question.
    case choice([String: String])
}
