//
//  QuizViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
public final class QuizViewModel {

    public private(set) var loading = false
    public private(set) var error: FlowMessage?
    public private(set) var selection: String?
    let router: AppRouter
    private let session: AppSessionViewModel
    private let useCases: AssessmentUseCases
    private var bank: QuestionBank?
    private var confirmed = false

    // MARK: - Initializer
    public init(session: AppSessionViewModel, useCases: AssessmentUseCases) {
        self.session = session
        self.router = session.router
        self.useCases = useCases
    }

    public let uiState = QuizUI()
    var busy: Bool { loading || session.saving }
    var feedback: FlowMessage? { error ?? session.error }
    var answeredCount: Int { session.progress.assessment?.answers.count ?? 0 }
    var asksToStart: Bool { !confirmed && answeredCount == 0 }
    var phase: Int { AdaptiveAssessment.phase(after: answeredCount).rawValue }
    var question: AssessmentQuestion? {
        guard let bank, let assessment = session.progress.assessment else { return nil }
        return AdaptiveAssessment.nextQuestion(for: assessment, in: bank)
    }

    // MARK: - Actions
    public func load(language: String) async {
        guard !busy, router.current == .quiz else { return }
        loading = true
        error = nil
        defer { loading = false }
        do {
            let started = try await useCases.start.execute(
                resuming: session.progress.assessment, language: language
            )
            try Task.checkCancellation()
            guard router.current == .quiz else { return }
            bank = started.bank
            if started.session != session.progress.assessment {
                var updated = session.progress
                updated.assessment = started.session
                guard await session.save(updated) else { return }
            }
            if started.session.isFinished {
                await finish(started.session)
            }
            await session.drainAuthState()
        } catch is CancellationError {
            return
        } catch {
            self.error = .quizFailed
        }
    }

    public func confirmStart() {
        confirmed = true
    }

    /// Gives up before the first question, discarding the onboarding draft.
    public func cancel() async {
        guard router.current == .quiz else { return }
        await session.restartOnboarding()
    }

    public func select(_ optionID: String) {
        guard !busy, question?.options.contains(where: { $0.id == optionID }) == true else { return }
        selection = optionID
    }

    public func advance(expectedIndex: Int) async {
        guard !busy, answeredCount == expectedIndex, router.current == .quiz,
              let selection, let bank, let assessment = session.progress.assessment,
              let answered = try? useCases.answer.execute(optionID: selection, session: assessment, bank: bank)
        else { return }
        error = nil
        if answered.isFinished {
            loading = true
            defer { loading = false }
            await finish(answered)
        } else {
            var updated = session.progress
            updated.assessment = answered
            _ = await session.save(updated)
            await session.drainAuthState()
        }
        if answeredCount != expectedIndex { self.selection = nil }
    }

    /// Stores the result before leaving the quiz, so it is never lost on the way.
    private func finish(_ assessment: AssessmentSession) async {
        do {
            _ = try await useCases.complete.execute(assessment)
        } catch {
            self.error = .saveFailed
            return
        }
        await session.advance(from: .quiz, to: .result) { $0.assessment = assessment }
    }
}
