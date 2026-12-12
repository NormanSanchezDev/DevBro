//
//  ErrorViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import Observation

@MainActor
@Observable
public final class ErrorViewModel {

    public private(set) var uiState: ErrorUI
    let router: AppRouter

    // MARK: - Initializer
    public init(router: AppRouter, message: FlowMessage) {
        self.router = router
        self.uiState = .init(message: message)
    }

    // MARK: - Actions
    public func retry() {
        router.pop()
    }
}
