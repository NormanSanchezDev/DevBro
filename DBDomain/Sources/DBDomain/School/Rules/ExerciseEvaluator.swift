//
//  ExerciseEvaluator.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Corrects an exercise against the answers of the curriculum. It passes only when every
/// part is right.
public enum ExerciseEvaluator {
    public static func evaluate(_ answer: ExerciseAnswer, for exercise: Exercise) -> ExerciseOutcome {
        let expected: [String: String]
        let given: [String: String]
        switch (exercise, answer) {
        case (.order(_, let solution), .order(let chosen)):
            expected = positions(solution)
            given = positions(chosen)
        case (.classify(_, let items), .classify(let chosen)):
            expected = Dictionary(items.map { ($0.id, $0.categoryID) }) { first, _ in first }
            given = chosen
        case (.choice(let questions), .choice(let chosen)):
            expected = Dictionary(questions.map { ($0.id, $0.correctOptionID) }) { first, _ in first }
            given = chosen
        default:
            return ExerciseOutcome(isPassed: false, wrongIDs: [])
        }
        let wrong = Set(expected.filter { given[$0.key] != $0.value }.keys)
        return ExerciseOutcome(isPassed: !expected.isEmpty && wrong.isEmpty, wrongIDs: wrong)
    }

    private static func positions(_ identifiers: [String]) -> [String: String] {
        Dictionary(identifiers.enumerated().map { ($1, String($0)) }) { first, _ in first }
    }
}
