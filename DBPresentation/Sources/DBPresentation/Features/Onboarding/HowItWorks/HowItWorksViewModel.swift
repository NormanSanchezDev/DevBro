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
    private(set) var tour: HowItWorksTour = .introduction
    let router: AppRouter
    private let session: AppSessionViewModel

    // MARK: - Initializer
    public init(session: AppSessionViewModel) {
        self.session = session
        self.router = session.router
    }

    var busy: Bool { session.saving }
    var feedback: FlowMessage? { session.error }

    var showsIntroduction: Bool { tour == .introduction }

    var step: HowItWorksStep? {
        guard case .showing(let step) = tour else { return nil }
        return step
    }

    var canContinue: Bool {
        !busy && (tour == .finished || step == .progress)
    }

    // MARK: - Actions
    public func dismissIntroduction() {
        guard tour == .introduction, let first = HowItWorksStep.allCases.first else { return }
        tour = .showing(first)
    }

    public func showNextTip() {
        guard let step else { return }
        tour = step.next.map(HowItWorksTour.showing) ?? .finished
    }

    public func selectAnswer(at index: Int) {
        guard uiState.answers.indices.contains(index) else { return }
        uiState.selectedAnswer = index
    }

    public func finish() async {
        guard tour == .finished else { return }
        await session.advance(from: .howItWorks, to: .registration)
    }
}
