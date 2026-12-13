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
    private var attempted = false
    public private(set) var selection: Set<String> = []
    let router: AppRouter
    private let session: AppSessionViewModel
    private let useCases: AssessmentUseCases
    private var bank: QuestionBank?

    // MARK: - Initializer
    public init(session: AppSessionViewModel, useCases: AssessmentUseCases) {
        self.session = session
        self.router = session.router
        self.useCases = useCases
    }

    public let uiState = QuizUI()
    var busy: Bool { loading || session.saving }
    var needsRetry: Bool { attempted && !busy && question == nil && router.current == .quiz }
    var answeredCount: Int { session.progress.assessment?.answers.count ?? 0 }
    var phase: AssessmentPhase { AdaptiveAssessment.phase(after: answeredCount) }
    var questionInPhase: Int {
        let earlier = AssessmentPhase.allCases.filter { $0.rawValue < phase.rawValue }
        return answeredCount - earlier.reduce(0) { $0 + AssessmentRules.length(of: $1) } + 1
    }
    var phaseLength: Int { AssessmentRules.length(of: phase) }
    var phaseIntroduction: AssessmentPhase? {
        guard question != nil, phase.rawValue > session.progress.introducedPhase ?? 0 else { return nil }
        return phase
    }
    var question: AssessmentQuestion? {
        guard let bank, let assessment = session.progress.assessment else { return nil }
        return AdaptiveAssessment.nextQuestion(for: assessment, in: bank)
    }

    // MARK: - Actions
    public func load(language: String) async {
        guard !busy, router.current == .quiz else { return }
        loading = true
        attempted = true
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
            session.report(.quizFailed)
        }
    }

    /// Records that the introduction of the current phase was read, so it is not shown again.
    public func startPhase() async {
        guard !busy, router.current == .quiz, let phase = phaseIntroduction else { return }
        var updated = session.progress
        updated.introducedPhase = phase.rawValue
        _ = await session.save(updated)
        await session.drainAuthState()
    }

    /// Gives up before the first question, discarding the onboarding draft.
    public func cancel() async {
        guard router.current == .quiz else { return }
        await session.restartOnboarding()
    }

    public func select(_ optionID: String) {
        guard !busy, let question, question.options.contains(where: { $0.id == optionID }) else { return }
        if !question.allowsMultipleSelection {
            selection = [optionID]
        } else if selection.remove(optionID) == nil {
            selection.insert(optionID)
        }
    }

    public func advance(expectedIndex: Int) async {
        guard !busy, answeredCount == expectedIndex, router.current == .quiz,
              !selection.isEmpty, let bank, let assessment = session.progress.assessment,
              let answered = try? useCases.answer.execute(optionIDs: selection, session: assessment, bank: bank)
        else { return }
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
        if answeredCount != expectedIndex { selection = [] }
    }

    /// Stores the result before leaving the quiz, so it is never lost on the way.
    private func finish(_ assessment: AssessmentSession) async {
        do {
            _ = try await useCases.complete.execute(assessment)
        } catch {
            session.report(.saveFailed)
            return
        }
        await session.advance(from: .quiz, to: .result) { $0.assessment = assessment }
    }
}
