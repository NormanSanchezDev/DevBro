//
//  DBCheckModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

/// Configures a selection indicator or a labeled selection control.
public struct DBCheckModel {
    let title: DBTextModel?
    let body: DBTextModel?
    let state: DBCheckState
    let onChange: ((Bool) -> Void)?

    /// Configures the visual indicator used inside another control.
    ///
    /// The indicator is visible when checked and keeps its footprint in every state.
    public init(state: DBCheckState) {
        self.state = state
        title = nil
        body = nil
        onChange = nil
    }

    /// Configures a standalone check with a visible, accessible label.
    ///
    /// - Parameters:
    ///   - title: The check's main label.
    ///   - body: Optional supporting text.
    ///   - state: The current selection state.
    ///   - onChange: Receives the proposed selected value after a press.
    public init(
        title: DBTextModel,
        body: DBTextModel? = nil,
        state: DBCheckState,
        onChange: @escaping (Bool) -> Void
    ) {
        self.title = title
        self.body = body
        self.state = state
        self.onChange = onChange
    }
}
