//
//  ExerciseBlueprint.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The evaluation criteria of a level: the verified pool an exercise is sampled from and the
/// right answer of each of its parts. Passing means getting every part right.
public enum ExerciseBlueprint: Hashable, Sendable {
    /// Steps listed in their correct order.
    case order(steps: [ExercisePiece], sample: Int)
    case classify(categories: [ExercisePiece], items: [ClassifiableItem], sample: Int)
    case choice(questions: [ChoiceQuestion], sample: Int)
}
