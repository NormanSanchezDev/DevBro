//
//  DBAnswerOutcome.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Whether a corrected answer was right.
///
/// ## Example
///
/// ```swift
/// let outcome: DBAnswerOutcome = chosen == solution ? .correct : .incorrect
/// ```
public enum DBAnswerOutcome: Hashable, Sendable {
    case correct
    case incorrect
}
