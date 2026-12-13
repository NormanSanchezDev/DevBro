//
//  PracticeQuizViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
final class PracticeQuizViewModel {
    let uiState = PracticeQuizUI()
    let area: KnowledgeArea
    private(set) var quiz: PracticeQuiz?
    private(set) var index = 0
    private(set) var selection: Set<String> = []
    private(set) var attempt: QuizAttempt?
    private(set) var busy = false
    private(set) var failed = false
    private var answers: [String: Set<String>] = [:]
    private let user: AuthUser
    private let session: AppSessionViewModel
    private let router: MainRouter
    private let practice: PracticeUseCases
    private let assessments: GetAssessmentUseCase

    // MARK: - Initializer
    init(
        area: KnowledgeArea,
        user: AuthUser,
        session: AppSessionViewModel,
        router: MainRouter,
        practice: PracticeUseCases,
        assessments: GetAssessmentUseCase
    ) {
        self.area = area
        self.user = user
        self.session = session
        self.router = router
        self.practice = practice
        self.assessments = assessments
    }

    var question: AssessmentQuestion? {
        guard attempt == nil, let quiz, quiz.questions.indices.contains(index) else { return nil }
        return quiz.questions[index]
    }

    var total: Int { quiz?.questions.count ?? 0 }

    // MARK: - Actions
    func load(language: String) async {
        guard quiz == nil, !busy else { return }
        busy = true
        failed = false
        defer { busy = false }
        do {
            let level = try? await assessments.latest(for: user.id)?.result.estimatedLevel
            quiz = try await practice.start.execute(area: area, ownerID: user.id, level: level, language: language)
        } catch {
            failed = true
            session.report(.practiceFailed)
        }
    }

    func select(_ optionID: String) {
        guard !busy, let question, question.options.contains(where: { $0.id == optionID }) else { return }
        if !question.allowsMultipleSelection {
            selection = [optionID]
        } else if selection.remove(optionID) == nil {
            selection.insert(optionID)
        }
    }

    func advance() async {
        guard !busy, !selection.isEmpty, let quiz, let question else { return }
        answers[question.id] = selection
        if index + 1 < quiz.questions.count {
            index += 1
            selection = []
            return
        }
        busy = true
        defer { busy = false }
        do {
            attempt = try await practice.submit.execute(quiz, answers: answers, ownerID: user.id)
        } catch {
            session.report(.saveFailed)
        }
    }

    func close() {
        router.pop()
    }
}
