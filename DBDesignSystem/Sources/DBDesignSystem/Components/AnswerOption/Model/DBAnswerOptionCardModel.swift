//
//  DBAnswerOptionCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// The content and selection state of a ``DBAnswerOptionCard``.
///
/// ## Example
///
/// ```swift
/// let model = DBAnswerOptionCardModel(
///     letter: "A",
///     title: .init("answer_first", bundle: .module),
///     isSelected: false,
///     action: { viewModel.select("a") }
/// )
/// ```
public struct DBAnswerOptionCardModel {
    let letter: String
    let title: DBTextModel
    let isSelected: Bool
    let identifier: String?
    let outcome: DBAnswerOutcome?
    let action: () -> Void

    /// Creates the content of one answer.
    ///
    /// - Parameters:
    ///   - letter: The visible identifier, such as `A`. It is not localized.
    ///   - title: The answer.
    ///   - isSelected: Whether the answer is currently chosen.
    ///   - identifier: An accessibility identifier for the card.
    ///   - outcome: The correction of the chosen answer. `nil` while it has not been checked.
    ///   - action: Runs when the card is pressed.
    public init(
        letter: String,
        title: DBTextModel,
        isSelected: Bool,
        identifier: String? = nil,
        outcome: DBAnswerOutcome? = nil,
        action: @escaping () -> Void
    ) {
        self.letter = letter
        self.title = title
        self.isSelected = isSelected
        self.identifier = identifier
        self.outcome = outcome
        self.action = action
    }
}
