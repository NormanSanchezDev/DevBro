//
//  QuizTutorialViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import Observation

@MainActor
@Observable
public final class QuizTutorialViewModel {

    public private(set) var uiState: QuizTutorialUI = .init()
    let router: AppRouter
    private let session: AppSessionViewModel?

    // MARK: - Initializer
    public init(router: AppRouter) {
        self.router = router
        self.session = nil
    }

    public init(session: AppSessionViewModel) {
        self.router = session.router
        self.session = session
    }

    var busy: Bool { session?.saving ?? false }
    var feedback: FlowMessage? { session?.error }

    // MARK: - Actions
    public func selectAnswer(at index: Int) {
        guard uiState.question.options.indices.contains(index) else { return }
        for position in uiState.question.options.indices {
            uiState.question.options[position].isChecked = position == index
        }
    }

    public func finishTutorial() {
        guard let session else {
            router.push(.quiz)
            return
        }
        Task { await session.advance(from: .tutorial, to: .quiz) }
    }
}
