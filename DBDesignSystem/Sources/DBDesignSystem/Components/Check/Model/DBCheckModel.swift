//
//  DBCheckModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

public struct DBCheckModel {
    let title: DBTextModel?
    let body: DBTextModel?
    let state: DBCheckState
    let onChange: ((Bool) -> Void)?

    /// Configures the visual indicator used inside another control.
    public init(state: DBCheckState) {
        self.state = state
        title = nil
        body = nil
        onChange = nil
    }

    /// Configures a standalone check with a visible, accessible label.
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
