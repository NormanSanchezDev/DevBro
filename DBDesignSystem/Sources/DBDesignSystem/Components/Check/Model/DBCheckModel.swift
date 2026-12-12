//
//  DBCheckModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

/// Configures a selection indicator or a labeled selection control.
///
/// ## Example
///
/// ```swift
/// let indicator = DBCheckModel(state: .checked)
///
/// let control = DBCheckModel(
///     title: .init("terms_title", bundle: .module),
///     body: .init("terms_detail", type: .caption, bundle: .module),
///     state: .unchecked,
///     onChange: { viewModel.acceptTerms($0) }
/// )
/// ```
public struct DBCheckModel {
    let title: DBTextModel?
    let body: DBTextModel?
    let state: DBCheckState
    let onChange: ((Bool) -> Void)?
    let identifier: String?

    /// Configures the visual indicator used inside another control.
    ///
    /// The indicator is visible when checked and keeps its footprint in every state.
    ///
    /// - Parameter state: The current selection state.
    public init(state: DBCheckState) {
        self.state = state
        title = nil
        body = nil
        onChange = nil
        identifier = nil
    }

    /// Configures a standalone check with a visible, accessible label.
    ///
    /// - Parameters:
    ///   - title: The check's main label.
    ///   - body: Optional supporting text.
    ///   - state: The current selection state.
    ///   - onChange: Receives the proposed selected value after a press.
    ///   - identifier: An accessibility identifier for the control.
    public init(
        title: DBTextModel,
        body: DBTextModel? = nil,
        state: DBCheckState,
        onChange: @escaping (Bool) -> Void,
        identifier: String? = nil
    ) {
        self.identifier = identifier
        self.title = title
        self.body = body
        self.state = state
        self.onChange = onChange
    }
}
