//
//  Exercise.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One exercise as it is presented.
public enum Exercise: Hashable, Sendable {
    /// Shuffled steps and the identifiers in the right order.
    case order(steps: [ExercisePiece], solution: [String])
    case classify(categories: [ExercisePiece], items: [ClassifiableItem])
    case choice(questions: [ChoiceQuestion])
}
