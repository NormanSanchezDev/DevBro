//
//  QuizTutorialViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
public final class QuizTutorialViewModel {

    public private(set) var uiState: QuizTutorialUI = .init()
    private(set) var tour: TutorialTour = .waiting
    let router: AppRouter
    private let session: AppSessionViewModel?
    private let tipDelay: Duration

    // MARK: - Initializer
    public init(router: AppRouter, tipDelay: Duration = .seconds(5)) {
        self.router = router
        self.session = nil
        self.tipDelay = tipDelay
    }

    public init(session: AppSessionViewModel, tipDelay: Duration = .seconds(5)) {
        self.router = session.router
        self.session = session
        self.tipDelay = tipDelay
    }

    var busy: Bool { session?.saving ?? false }
    var feedback: FlowMessage? { session?.error }

    var step: TutorialStep? {
        guard case .showing(let step) = tour else { return nil }
        return step
    }

    var canContinue: Bool {
        !busy && (tour == .finished || step == .continueButton)
    }

    // MARK: - Actions
    public func startTour() async {
        guard tour == .waiting else { return }
        do {
            try await Task.sleep(for: tipDelay)
        } catch {
            return
        }
        guard tour == .waiting, let first = TutorialStep.allCases.first else { return }
        tour = .showing(first)
    }

    public func showNextTip() {
        guard let step else { return }
        tour = step.next.map(TutorialTour.showing) ?? .finished
    }

    public func selectAnswer(at index: Int) {
        NSLog("DBTRACE select %d", index)
        guard uiState.question.options.indices.contains(index) else { return }
        for position in uiState.question.options.indices {
            uiState.question.options[position].isChecked = position == index
        }
    }

    public func finishTutorial() {
        NSLog("DBTRACE finish tour=%@ route=%@", "\(tour)", "\(router.current)")
        guard tour == .finished else { return }
        guard let session else {
            router.push(.quiz)
            return
        }
        Task { await session.advance(from: .tutorial, to: .quiz) }
    }
}
