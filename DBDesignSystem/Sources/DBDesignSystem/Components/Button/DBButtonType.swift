//
//  DBButtonType.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

/// Selects the prominence and availability of a themed button.
///
/// ## Example
///
/// ```swift
/// DBButton("flow_continue", type: canContinue ? .primary : .disabled, bundle: .module) {
///     viewModel.continueFlow()
/// }
/// ```
public enum DBButtonType: String, CaseIterable, Identifiable {
    /// The main action of a screen, with a tinted prominent glass style.
    case primary
    /// A supporting action, with a glass style.
    case secondary
    /// A quiet action, shown as tinted text.
    case tertiary
    /// A quiet action, shown as text in the theme's action color.
    case highlight
    /// An unavailable action. The button ignores presses.
    case disabled

    /// The variant itself, so the cases can drive a `ForEach`.
    public var id: Self { self }
}
