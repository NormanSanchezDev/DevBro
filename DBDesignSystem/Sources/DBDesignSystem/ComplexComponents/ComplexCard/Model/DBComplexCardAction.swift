//
//  DBComplexCardAction.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

/// Identifies the button of a ``DBComplexCard`` that was pressed.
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
    /// The main button of the card.
    case primary
    /// The supporting button.
    case secondary
    /// The quiet button.
    case tertiary
}
