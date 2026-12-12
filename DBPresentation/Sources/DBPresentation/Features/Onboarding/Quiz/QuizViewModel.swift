//
//  QuizViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import DBDomain
import Foundation
import Observation
import SwiftUI
import DBShared

@MainActor
@Observable
public final class QuizViewModel {
    private let session: AppSessionViewModel
    private let generate: GenerateOnboardingQuizUseCase
    public private(set) var loading = false
    public private(set) var error: FlowMessage?
    public private(set) var selection: Int?

    init(session: AppSessionViewModel, generate: GenerateOnboardingQuizUseCase) {
        self.session = session
        self.generate = generate
    }

    var busy: Bool { loading || session.saving }
    var feedback: FlowMessage? { error ?? session.error }
    var index: Int { session.progress.assessment?.answers.count ?? 0 }
    var total: Int { session.progress.assessment?.questions.count ?? 0 }
    var question: AssessmentQuestion? {
        guard let assessment = session.progress.assessment,
              assessment.questions.indices.contains(index) else { return nil }
        return assessment.questions[index]
    }

    var header: DBHeaderModel {
        if let question {
            return .init(title: LocalizedStringKey(question.title), subtitle: LocalizedStringKey(question.description), bundle: .module)
        }
        return .init(title: "quiz_title", subtitle: "quiz_summary", bundle: .module)
    }

    func load(language: String) async {
        guard !busy, session.router.current == .quiz, session.progress.assessment == nil else {
            if session.progress.assessment?.level != nil && session.router.current == .quiz {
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
            guard session.router.current == .quiz else { return }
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

    func select(_ option: Int) {
        guard !busy, question?.options.indices.contains(option) == true else { return }
        selection = option
    }

    func advance(expectedIndex: Int) async {
        guard !busy, index == expectedIndex, session.router.current == .quiz,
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
