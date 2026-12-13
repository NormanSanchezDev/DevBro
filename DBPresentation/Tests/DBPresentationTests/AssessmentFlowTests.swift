//
//  AssessmentFlowTests.swift
//  DBPresentationTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Foundation
import SwiftUI
import Testing
@testable import DBPresentation

// MARK: - Onboarding to registration

@MainActor
@Test func resultTravelsFromTheQuizToTheNewAccount() async throws {
    let fixture = sessionFixture()
    let model = fixture.model
    await openQuiz(model)
    await completeQuiz(model, dependencies: fixture.dependencies)
    let result = SeniorityAssignedViewModel(session: model, useCases: fixture.dependencies.assessment)
    await result.load(language: "en")
    #expect(result.record?.result.insight == "Insight")
    #expect(result.uiState.score != nil)
    #expect(result.uiState.insight != nil)
    try render(SeniorityAssignedView(viewModel: result))
    await result.next(language: "en")
    #expect(model.router.current == .howItWorks)

    let owner = fixture.auth.session.user.id
    #expect(await model.registerPending(email: "dev@example.com", userID: owner, confirmation: true))
    #expect(await fixture.assessments.stored.first?.ownerID == owner)
    await model.finishAuthentication(fixture.auth.session)
    #expect(model.router.root == .main)
    await model.finishSynchronization()
    #expect(await fixture.assessments.stored.first?.syncStatus == .synced)
    #expect(await fixture.remote.stored.count == 1)

    let main = MainContainerViewModel(user: fixture.auth.session.user, session: model,
                                      signOut: fixture.dependencies.authentication.signOut,
                                      assessments: fixture.dependencies.assessment.get)
    await main.load()
    #expect(main.learningLevel == DeveloperKnowledgeLevel.senior.alignmentKey)
}

@MainActor
@Test func failedUploadStaysPendingAndRetriesWithoutDuplicates() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await openQuiz(model)
    await completeQuiz(model, dependencies: fixture.dependencies)
    await fixture.remote.setFailing(true)
    await model.finishAuthentication(fixture.auth.session)
    await model.finishSynchronization()
    #expect(model.router.root == .main)
    #expect(await fixture.assessments.stored.first?.syncStatus == .pending)
    await fixture.remote.setFailing(false)
    model.synchronize()
    await model.finishSynchronization()
    model.synchronize()
    await model.finishSynchronization()
    #expect(await fixture.assessments.stored.first?.syncStatus == .synced)
    #expect(await fixture.remote.stored.count == 1)
}

@Test func everyLevelAndAreaHasCatalogText() {
    let keys = DeveloperKnowledgeLevel.allCases.flatMap { [$0.nameCatalogKey, $0.alignmentCatalogKey] } +
        KnowledgeArea.allCases.map(\.nameCatalogKey) +
        ["quiz_instruction_single", "quiz_instruction_multiple", "quiz_phase_start"] +
        AssessmentPhase.allCases.flatMap { ["quiz_phase\($0.rawValue)_title", "quiz_phase\($0.rawValue)_message"] }
    for key in keys {
        #expect(String(localized: String.LocalizationValue(key), bundle: .module) != key)
    }
}

// MARK: - Phase introductions

@MainActor
@Test func eachPhaseIsIntroducedOnceAndRestartsItsCounter() async throws {
    let fixture = sessionFixture()
    let model = fixture.model
    await openQuiz(model)
    let quiz = QuizViewModel(session: model, useCases: fixture.dependencies.assessment)
    await quiz.load(language: "es")
    #expect(quiz.phaseIntroduction == .foundations)
    try render(QuizView(viewModel: quiz))
    await quiz.startPhase()
    #expect(quiz.phaseIntroduction == nil)
    #expect(model.progress.introducedPhase == 1)

    let relaunched = sessionFixture(progress: await fixture.progress.snapshot(), assessments: fixture.assessments)
    await relaunched.model.restore()
    let resumed = QuizViewModel(session: relaunched.model, useCases: relaunched.dependencies.assessment)
    await resumed.load(language: "es")
    #expect(resumed.phaseIntroduction == nil)

    for index in 0..<AssessmentRules.length(of: .foundations) {
        #expect(quiz.questionInPhase == index + 1)
        answerCorrectly(quiz)
        await quiz.advance(expectedIndex: index)
    }
    #expect(quiz.phaseIntroduction == .softwareDesign)
    #expect(quiz.questionInPhase == 1)
    #expect(quiz.phaseLength == AssessmentRules.length(of: .softwareDesign))
    try render(QuizView(viewModel: quiz))
    await quiz.startPhase()
    #expect(quiz.phaseIntroduction == nil)
    #expect(model.progress.introducedPhase == 2)
}

@MainActor
@Test func singleAnswersReplaceAndMultipleAnswersToggle() async throws {
    let fixture = sessionFixture()
    let model = fixture.model
    await openQuiz(model)
    let quiz = QuizViewModel(session: model, useCases: fixture.dependencies.assessment)
    await quiz.load(language: "en")
    var seen: Set<Bool> = []
    while let question = quiz.question, seen.count < 2 {
        quiz.select("a")
        quiz.select("b")
        if question.allowsMultipleSelection {
            #expect(quiz.selection == ["a", "b"])
            quiz.select("b")
            #expect(quiz.selection == ["a"])
            try render(QuizView(viewModel: quiz))
            quiz.select("a")
            #expect(quiz.selection.isEmpty)
        } else {
            #expect(quiz.selection == ["b"])
        }
        seen.insert(question.allowsMultipleSelection)
        answerCorrectly(quiz)
        await quiz.advance(expectedIndex: quiz.answeredCount)
    }
    #expect(seen.count == 2)
}

@MainActor
@Test func cancellingTheQuizReturnsToWelcomeWithAnEmptyStack() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await openQuiz(model)
    let quiz = QuizViewModel(session: model, useCases: fixture.dependencies.assessment)
    await quiz.load(language: "es")
    await quiz.cancel()
    #expect(model.router.root == .welcome)
    #expect(model.router.path.isEmpty)
    #expect(model.progress.step == .welcome)
    #expect(model.progress.assessment == nil)
    let relaunched = sessionFixture(progress: await fixture.progress.snapshot())
    await relaunched.model.restore()
    #expect(relaunched.model.router.current == .welcome)
}

// MARK: - Recovery

@MainActor
@Test func interruptedQuizResumesAtTheSameQuestion() async throws {
    let fixture = sessionFixture()
    let model = fixture.model
    await openQuiz(model)
    let quiz = QuizViewModel(session: model, useCases: fixture.dependencies.assessment)
    await quiz.load(language: "en")
    quiz.select("z")
    #expect(quiz.selection.isEmpty)
    quiz.select("a")
    await quiz.advance(expectedIndex: 0)
    let question = quiz.question
    #expect(quiz.selection.isEmpty)
    #expect(quiz.phase == .foundations)
    quiz.select("a")
    try render(QuizView(viewModel: quiz))

    let resumed = sessionFixture(progress: await fixture.progress.snapshot(), assessments: fixture.assessments)
    await resumed.model.restore()
    #expect(resumed.model.router.current == .quiz)
    let again = QuizViewModel(session: resumed.model, useCases: resumed.dependencies.assessment)
    await again.load(language: "es")
    #expect(again.answeredCount == 1)
    #expect(again.question == question)
}

@MainActor
@Test func aFailedResultWriteKeepsTheQuizOpen() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await openQuiz(model)
    await fixture.assessments.setFailing(true)
    let quiz = await completeQuiz(model, dependencies: fixture.dependencies)
    #expect(model.router.current == .quiz)
    #expect(model.notice == .saveFailed)
    #expect(quiz.answeredCount == 27)
    await fixture.assessments.setFailing(false)
    quiz.select("a")
    await quiz.advance(expectedIndex: 27)
    #expect(model.router.current == .seniorityAssigned)
    #expect(await fixture.assessments.stored.count == 1)
}

@MainActor
@Test func unavailableBankReportsWithoutAdvancing() async throws {
    let fixture = sessionFixture()
    let model = fixture.model
    await openQuiz(model)
    var useCases = fixture.dependencies.assessment
    useCases = .init(bank: TestBank(fails: true), local: fixture.assessments, remote: fixture.remote,
                     insight: TestInsight())
    let quiz = QuizViewModel(session: model, useCases: useCases)
    await quiz.load(language: "en")
    #expect(model.notice == .quizFailed)
    #expect(quiz.needsRetry)
    model.dismissNotice()
    #expect(quiz.needsRetry)
    #expect(quiz.question == nil)
    #expect(model.router.current == .quiz)
    try render(QuizView(viewModel: quiz))
}

@MainActor
@Test func resultScreenWithoutAnAssessmentReturnsBack() async throws {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    model.router.push(.seniorityAssigned)
    let result = SeniorityAssignedViewModel(session: model, useCases: fixture.dependencies.assessment)
    await result.load(language: "en")
    #expect(result.uiState.score == nil)
    try render(SeniorityAssignedView(viewModel: result))
    await result.next(language: "en")
    #expect(model.router.path.isEmpty)
}

// MARK: - Helpers

@MainActor
private func openQuiz(_ model: AppSessionViewModel) async {
    await model.restore()
    await model.advance(from: .welcome, to: .experience)
    await model.changeExperience(.experienced)
    await model.advance(from: .tutorial, to: .quiz)
}

@MainActor
@discardableResult
func completeQuiz(_ model: AppSessionViewModel, dependencies: AppDependencies) async -> QuizViewModel {
    let quiz = QuizViewModel(session: model, useCases: dependencies.assessment)
    await quiz.load(language: "es")
    while model.router.current == .quiz, model.notice == nil, quiz.question != nil {
        let index = quiz.answeredCount
        answerCorrectly(quiz)
        await quiz.advance(expectedIndex: index)
        await quiz.advance(expectedIndex: index)
    }
    return quiz
}

/// Marks exactly the right answers, assuming nothing is selected yet.
@MainActor
private func answerCorrectly(_ quiz: QuizViewModel) {
    let correct = quiz.question?.correctOptionIDs ?? []
    for id in correct.sorted() where !quiz.selection.contains(id) {
        quiz.select(id)
    }
}

@MainActor
private func render(_ view: some View) throws {
    let size = CGSize(width: 320, height: 568)
    let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
    #expect(try #require(renderer.cgImage).size == size)
}

// MARK: - Doubles

struct TestBank: QuestionBankRepository {
    var fails = false

    func bank(language: String) async throws -> QuestionBank {
        if fails { throw AssessmentError.bankUnavailable }
        let levels: [QuestionDifficulty] = [.introductory, .introductory, .intermediate, .intermediate,
                                            .intermediate, .advanced, .advanced]
        let options = ["a", "b", "c", "d"].map { AssessmentOption(id: $0, text: "Option \($0)") }
        return .init(version: "1", questions: KnowledgeArea.allCases.flatMap { area in
            levels.enumerated().map { index, difficulty in
                AssessmentQuestion(id: "\(area.rawValue)-\(index)", area: area, difficulty: difficulty,
                                   topic: area.rawValue, statement: "Question 100% \(index)?",
                                   context: "A short scenario.", code: "int a = 1;", options: options,
                                   correctOptionIDs: index == 2 ? ["a", "b"] : ["a"], explanation: "Because.")
            }
        })
    }
}

actor TestAssessments: AssessmentRepository {
    var stored: [AssessmentRecord] = []
    private var failing = false

    func setFailing(_ value: Bool) { failing = value }
    func records() -> [AssessmentRecord] { stored }
    func upsert(_ record: AssessmentRecord) throws {
        if failing { throw CocoaError(.fileWriteNoPermission) }
        if let index = stored.firstIndex(where: { $0.id == record.id }) {
            stored[index] = record
        } else {
            stored.append(record)
        }
    }
}

actor TestRemote: AssessmentRemoteRepository {
    var stored: [UUID: AssessmentRecord] = [:]
    private var failing = false

    func setFailing(_ value: Bool) { failing = value }
    func submit(_ record: AssessmentRecord, for userID: UUID) throws {
        if failing { throw URLError(.notConnectedToInternet) }
        stored[record.id] = record
    }
    func latest(for userID: UUID) -> AssessmentRecord? { stored.values.first }
}

struct TestInsight: AssessmentInsightRepository {
    func explain(_ result: AssessmentResult, language: String) async throws -> String { "Insight" }
}
