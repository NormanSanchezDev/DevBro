//
//  DBComplexCardAction.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

/// Identifies what was pressed on a ``DBComplexCard``.
///
/// ## Example
///
/// ```swift
/// DBComplexCard(model: .init(title: "main_title", bundle: .module)) { action in
///     if action == .primary {
///         viewModel.continueFlow()
///     }
/// }
/// ```
public enum DBComplexCardAction: CaseIterable, Sendable {
    /// The whole card, which is pressable when it has no buttons.
    case card
    /// The main button of the card.
    case primary
    /// The supporting button.
    case secondary
    /// The quiet button.
    case tertiary
}
