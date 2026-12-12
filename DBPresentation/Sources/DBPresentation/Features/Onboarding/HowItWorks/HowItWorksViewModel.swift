//
//  HowItWorksViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import Observation

@MainActor
@Observable
public final class HowItWorksViewModel {

    public private(set) var uiState: HowItWorksUI = .init()
    let router: AppRouter
    private let session: AppSessionViewModel

    // MARK: - Initializer
    public init(session: AppSessionViewModel) {
        self.session = session
        self.router = session.router
    }

    var busy: Bool { session.saving }
    var feedback: FlowMessage? { session.error }

    // MARK: - Actions
    public func previous() {
        guard !uiState.isFirstStep else { return }
        uiState = .init(step: uiState.step - 1)
    }

    public func next() async {
        if uiState.isLastStep {
            await session.advance(from: .howItWorks, to: .registration)
        } else {
            uiState = .init(step: uiState.step + 1)
        }
    }
}
