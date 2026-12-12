//
//  AssessmentTests.swift
//  DBDomainTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation
import Testing
@testable import DBDomain

// MARK: - Adaptive strategy

@Test func perfectAttemptCoversEveryPhaseAndIsSenior() throws {
    let session = try play { _ in true }
    let result = AssessmentScorer.result(for: session, completedAt: .now)
    #expect(session.answers.count == AssessmentRules.maximumLength)
    #expect(Set(session.answers.map(\.questionID)).count == 28)
    #expect(Set(session.answers.map(\.area)) == Set(KnowledgeArea.allCases))
    #expect(result.estimatedLevel == .senior)
    #expect(result.overallScore == 100)
    #expect(result.confidence == .high)
    #expect(result.unevaluatedAreas.isEmpty)
    #expect(result.strengths.count == 12)
    #expect(result.recommendedLearningTopics.isEmpty)
}

@Test func failingFoundationsStopsEarlyWithoutInventingWeaknesses() throws {
    let session = try play { _ in false }
    let result = AssessmentScorer.result(for: session, completedAt: .now)
    #expect(session.answers.count == 8)
    #expect(result.estimatedLevel == .beginner)
    #expect(result.confidence == .low)
    #expect(result.dimensions[.engineeringJudgment] == nil)
    #expect(result.unevaluatedAreas.contains(.concurrency))
    #expect(!result.improvementAreas.contains(.concurrency))
    #expect(result.improvementAreas.contains(.programmingFundamentals))
    #expect(!result.recommendedLearningTopics.isEmpty)
}

@Test func weakDesignStopsAfterTheSecondPhase() throws {
    let session = try play { $0.count < 4 }
    #expect(session.answers.count == 16)
    let result = AssessmentScorer.result(for: session, completedAt: .now)
    #expect(result.confidence == .medium)
    #expect(result.estimatedLevel == .beginner)
}

@Test func missingAdvancedEvidenceSkipsJudgment() throws {
    let none = try play { $0.count < 12 }
    #expect(none.answers.count == 24)
    #expect(AssessmentScorer.result(for: none, completedAt: .now).estimatedLevel != .senior)
}

@Test func secondQuestionOfAnAreaMovesOneLevel() throws {
    let bank = makeBank()
    let answer = AnswerAssessmentUseCase()
    var session = AssessmentSession(bankVersion: bank.version, seed: 7)
    for index in 0..<8 {
        let question = try #require(AdaptiveAssessment.nextQuestion(for: session, in: bank))
        let succeed = index != 1
        session = try answer.execute(optionIDs: [succeed ? "a" : "b"], session: session, bank: bank)
        #expect(question.id == session.answers.last?.questionID)
    }
    #expect(session.answers.prefix(4).allSatisfy { $0.difficulty == .introductory })
    #expect(session.answers[4].difficulty == .intermediate)
    #expect(session.answers[5].difficulty == .introductory)
}

@Test func nextQuestionIsStableForTheSameSessionAndFallsBackToTheClosestDifficulty() {
    let bank = makeBank()
    let session = AssessmentSession(bankVersion: bank.version, seed: 42)
    #expect(AdaptiveAssessment.nextQuestion(for: session, in: bank) ==
            AdaptiveAssessment.nextQuestion(for: session, in: bank))
    let onlyAdvanced = QuestionBank(version: "1", questions: bank.questions.filter { $0.difficulty == .advanced })
    #expect(AdaptiveAssessment.nextQuestion(for: session, in: onlyAdvanced)?.difficulty == .advanced)
    #expect(AdaptiveAssessment.phase(after: 40) == .engineeringJudgment)
}

@Test func multipleSelectionCountsOnlyTheExactSet() throws {
    let bank = makeBank(correct: ["a", "c"])
    let session = AssessmentSession(bankVersion: bank.version, seed: 7)
    let answer = AnswerAssessmentUseCase()
    func grade(_ selection: Set<String>) throws -> Bool {
        try #require(answer.execute(optionIDs: selection, session: session, bank: bank).answers.last).isCorrect
    }
    #expect(try grade(["a", "c"]))
    #expect(try !grade(["a"]))
    #expect(try !grade(["a", "b", "c"]))
    #expect(throws: AssessmentError.invalidAnswer) { try grade([]) }
    #expect(throws: AssessmentError.invalidAnswer) { try grade(["a", "z"]) }
    #expect(throws: AssessmentError.invalidAnswer) {
        try answer.execute(optionIDs: ["a", "b"], session: session, bank: makeBank())
    }
}

// MARK: - Classification

@Test func levelRequiresEvidencePerDimension() {
    let strong = Dictionary(uniqueKeysWithValues: AssessmentDimension.allCases.map { ($0, 90) })
    let advanced = (0..<28).map { answer($0, difficulty: .advanced) }
    #expect(SeniorityClassifier.level(dimensions: strong, overall: 90, answers: advanced) == .senior)
    var weakArchitecture = strong
    weakArchitecture[.architecture] = 60
    #expect(SeniorityClassifier.level(dimensions: weakArchitecture, overall: 90, answers: advanced) == .midLevel)
    #expect(SeniorityClassifier.level(dimensions: strong, overall: 90, answers: Array(advanced.prefix(10))) == .junior)
    var missingDesign = strong
    missingDesign[.softwareDesign] = nil
    #expect(SeniorityClassifier.level(dimensions: missingDesign, overall: 90, answers: advanced) == .junior)
    #expect(SeniorityClassifier.level(dimensions: [.fundamentals: 40], overall: 90, answers: advanced) == .beginner)
}

@Test func overallScoreWeighsOnlyEvaluatedDimensions() {
    #expect(AssessmentScorer.overallScore([:]) == 0)
    #expect(AssessmentScorer.overallScore([.fundamentals: 80, .engineeringJudgment: 20]) == 60)
}

// MARK: - Validation

@Test func rejectsAmbiguousQuestions() {
    let options = ["a", "b", "c", "d"].map { AssessmentOption(id: $0, text: "Text \($0)") }
    func question(statement: String = "S", options: [AssessmentOption], correct: Set<String> = ["a"], context: String = "C") -> AssessmentQuestion {
        .init(id: "q", area: .concurrency, difficulty: .advanced, topic: "t", statement: statement,
              context: context, options: options, correctOptionIDs: correct, explanation: "e")
    }
    #expect(question(options: options).isValid)
    #expect(!question(statement: " ", options: options).isValid)
    #expect(!question(options: Array(options.prefix(3))).isValid)
    #expect(!question(options: options, correct: ["z"]).isValid)
    #expect(!question(options: options, correct: []).isValid)
    #expect(!question(options: options, correct: ["a", "b", "c", "d"]).isValid)
    #expect(!question(options: options, context: " ").isValid)
    #expect(!question(options: options).allowsMultipleSelection)
    #expect(question(options: options, correct: ["a", "c"]).allowsMultipleSelection)
    #expect(!question(options: Array(options.prefix(3)) + [.init(id: "d", text: " text A ")]).isValid)
    #expect(!question(options: Array(options.prefix(3)) + [.init(id: "a", text: "Other")]).isValid)
}

// MARK: - Use cases

@Test func startResumesOnlyRecoverableSessions() async throws {
    let start = StartAssessmentUseCase(repository: BankStub(bank: makeBank()))
    let fresh = try await start.execute(resuming: nil, language: "en")
    var session = try AnswerAssessmentUseCase().execute(optionIDs: ["a"], session: fresh.session, bank: fresh.bank)
    #expect(try await start.execute(resuming: session, language: "es").session == session)
    session.answers.append(answer(99, difficulty: .advanced))
    #expect(try await start.execute(resuming: session, language: "en").session.answers.isEmpty)
    let invalid = StartAssessmentUseCase(repository: BankStub(bank: .init(version: "1", questions: [])))
    await #expect(throws: AssessmentError.invalidBank) { try await invalid.execute(resuming: nil, language: "en") }
    #expect(throws: AssessmentError.invalidAnswer) {
        try AnswerAssessmentUseCase().execute(optionIDs: ["z"], session: fresh.session, bank: fresh.bank)
    }
}

@Test func completionIsStoredOnce() async throws {
    let store = StoreStub()
    let complete = CompleteAssessmentUseCase(repository: store)
    await #expect(throws: AssessmentError.incomplete) {
        try await complete.execute(AssessmentSession(bankVersion: "1", seed: 1))
    }
    let session = try play { _ in true }
    let first = try await complete.execute(session)
    let second = try await complete.execute(session, now: .distantFuture)
    #expect(first == second)
    #expect(await store.stored.count == 1)
    #expect(first.syncStatus == .pending && first.ownerID == nil)
}

@Test func synchronizationKeepsFailuresPendingAndNeverDuplicates() async throws {
    let store = StoreStub()
    let remote = RemoteStub()
    let record = try await CompleteAssessmentUseCase(repository: store).execute(try play { _ in true })
    let sync = SyncAssessmentsUseCase(repository: store, remote: remote)
    let owner = UUID()
    await remote.setFailing(true)
    #expect(try await sync.execute(for: owner) == false)
    #expect(await store.stored.first?.syncStatus == .pending)
    #expect(await store.stored.first?.ownerID == owner)
    await remote.setFailing(false)
    #expect(try await sync.execute(for: UUID()))
    #expect(await remote.stored.isEmpty)
    #expect(try await sync.execute(for: owner))
    #expect(try await sync.execute(for: owner))
    #expect(await remote.stored.keys.map { $0 } == [record.id])
    #expect(await store.stored.first?.syncStatus == .synced)
}

@Test func reservationBlocksOtherAccounts() async throws {
    let store = StoreStub()
    let remote = RemoteStub()
    let record = try await CompleteAssessmentUseCase(repository: store).execute(try play { _ in true })
    let sync = SyncAssessmentsUseCase(repository: store, remote: remote)
    let owner = UUID()
    try await sync.reserve(record.id, for: owner)
    try await sync.reserve(UUID(), for: owner)
    try await sync.execute(for: UUID())
    #expect(await remote.stored.isEmpty)
    try await sync.execute(for: owner)
    #expect(await remote.stored.count == 1)
    try await sync.reserve(record.id, for: UUID())
    #expect(await store.stored.first?.ownerID == owner)
}

@Test func latestAssessmentFallsBackToTheAccountCopy() async throws {
    let store = StoreStub()
    let remote = RemoteStub()
    let record = try await CompleteAssessmentUseCase(repository: StoreStub()).execute(try play { _ in true })
    let owner = UUID()
    let get = GetAssessmentUseCase(repository: store, remote: remote)
    #expect(try await get.latest(for: owner) == nil)
    try await remote.submit(record, for: owner)
    let downloaded = try #require(try await get.latest(for: owner))
    #expect(downloaded.ownerID == owner && downloaded.syncStatus == .synced)
    await remote.setFailing(true)
    #expect(try await get.latest(for: owner) == downloaded)
    #expect(try await get.execute(id: record.id) == downloaded)
}

@Test func explanationIsGeneratedOnce() async throws {
    let store = StoreStub()
    let record = try await CompleteAssessmentUseCase(repository: store).execute(try play { _ in true })
    let insight = InsightStub()
    let explain = ExplainAssessmentUseCase(repository: store, insight: insight)
    #expect(try await explain.execute(id: record.id, language: "es")?.result.insight == "Texto")
    #expect(try await explain.execute(id: record.id, language: "es")?.result.insight == "Texto")
    #expect(await insight.calls == 1)
    #expect(try await explain.execute(id: UUID(), language: "es") == nil)
}

// MARK: - Fixtures

private func makeBank(correct: Set<String> = ["a"]) -> QuestionBank {
    let levels: [QuestionDifficulty] = [.introductory, .introductory, .intermediate, .intermediate,
                                        .intermediate, .advanced, .advanced]
    let options = ["a", "b", "c", "d"].map { AssessmentOption(id: $0, text: "Option \($0)") }
    return .init(version: "1", questions: KnowledgeArea.allCases.flatMap { area in
        levels.enumerated().map { index, difficulty in
            AssessmentQuestion(id: "\(area.rawValue)-\(index)", area: area, difficulty: difficulty,
                               topic: "\(area.rawValue).\(index)", statement: "Question", context: "Context", options: options,
                               correctOptionIDs: correct, explanation: "Because")
        }
    })
}

private func play(_ succeeds: ([AssessmentAnswer]) -> Bool) throws -> AssessmentSession {
    let bank = makeBank()
    let answer = AnswerAssessmentUseCase()
    var session = AssessmentSession(bankVersion: bank.version, seed: 3)
    while AdaptiveAssessment.nextQuestion(for: session, in: bank) != nil {
        session = try answer.execute(optionIDs: [succeeds(session.answers) ? "a" : "b"], session: session, bank: bank)
    }
    return session
}

private func answer(_ index: Int, difficulty: QuestionDifficulty) -> AssessmentAnswer {
    .init(questionID: "extra-\(index)", optionIDs: ["a"], area: .concurrency, difficulty: difficulty,
          topic: "topic", isCorrect: true)
}

private struct BankStub: QuestionBankRepository {
    let bank: QuestionBank
    func bank(language: String) -> QuestionBank { bank }
}

private actor StoreStub: AssessmentRepository {
    var stored: [AssessmentRecord] = []
    func records() -> [AssessmentRecord] { stored }
    func upsert(_ record: AssessmentRecord) {
        if let index = stored.firstIndex(where: { $0.id == record.id }) {
            stored[index] = record
        } else {
            stored.append(record)
        }
    }
}

private actor RemoteStub: AssessmentRemoteRepository {
    var stored: [UUID: AssessmentRecord] = [:]
    var failing = false
    func setFailing(_ value: Bool) { failing = value }
    func submit(_ record: AssessmentRecord, for userID: UUID) throws {
        if failing { throw URLError(.notConnectedToInternet) }
        stored[record.id] = record
    }
    func latest(for userID: UUID) throws -> AssessmentRecord? {
        if failing { throw URLError(.notConnectedToInternet) }
        return stored.values.first
    }
}

private actor InsightStub: AssessmentInsightRepository {
    var calls = 0
    func explain(_ result: AssessmentResult, language: String) -> String {
        calls += 1
        return "  Texto \n"
    }
}
