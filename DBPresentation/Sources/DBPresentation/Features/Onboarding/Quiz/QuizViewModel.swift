//
//  QuizViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Foundation
import Observation

@MainActor
@Observable
public final class QuizViewModel {

    public private(set) var loading = false
    public private(set) var error: FlowMessage?
    public private(set) var selection: Int?
    let router: AppRouter
    private let session: AppSessionViewModel
    private let generate: GenerateOnboardingQuizUseCase

    // MARK: - Initializer
    public init(session: AppSessionViewModel, generate: GenerateOnboardingQuizUseCase) {
        self.session = session
        self.router = session.router
        self.generate = generate
    }

    public var uiState: QuizUI { .init(question: question) }
    var busy: Bool { loading || session.saving }
    var feedback: FlowMessage? { error ?? session.error }
    var index: Int { session.progress.assessment?.answers.count ?? 0 }
    var total: Int { session.progress.assessment?.questions.count ?? 0 }
    var question: AssessmentQuestion? {
        guard let assessment = session.progress.assessment,
              assessment.questions.indices.contains(index) else { return nil }
        return assessment.questions[index]
    }

    // MARK: - Actions
    public func load(language: String) async {
        guard !busy, router.current == .quiz, session.progress.assessment == nil else {
            if session.progress.assessment?.level != nil && router.current == .quiz {
                await session.advance(from: .quiz, to: .result)
            }
            return
        }
        loading = true
        error = nil
        defer { loading = false }
        do {
            let assessment = try await generate.execute(language: language)
            try Task.checkCancellation()
            guard router.current == .quiz else { return }
            var updated = session.progress
            updated.assessment = assessment
            _ = await session.save(updated)
            await session.drainAuthState()
        } catch is CancellationError {
            return
        } catch {
            self.error = .init(assessment: error)
        }
    }

    public func select(_ option: Int) {
        guard !busy, question?.options.indices.contains(option) == true else { return }
        selection = option
    }

    public func advance(expectedIndex: Int) async {
        guard !busy, index == expectedIndex, router.current == .quiz,
              let selection, var assessment = session.progress.assessment else { return }
        assessment.answer(selection, at: index)
        if assessment.level != nil {
            await session.advance(from: .quiz, to: .result) { $0.assessment = assessment }
        } else {
            var updated = session.progress
            updated.assessment = assessment
            _ = await session.save(updated)
            await session.drainAuthState()
        }
        if index != expectedIndex { self.selection = nil }
    }
}
