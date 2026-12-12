//
//  DBQuestionCardPart.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

/// The parts of a ``DBQuestionCard`` that a spotlight can highlight.
///
/// ## Example
///
/// ```swift
/// content.dbSpotlight(target: DBQuestionCardPart.code, tip: tip) {}
/// ```
public enum DBQuestionCardPart: Hashable, Sendable {
    /// The question itself.
    case title
    /// The context below the question.
    case description
    /// The source code viewer.
    case code
    /// The instruction above the answers.
    case disclaimer
    /// The list of answers.
    case answers
}
