//
//  PracticeTests.swift
//  DBDomainTests
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation
import Testing
@testable import DBDomain

// MARK: - Quizzes

@Test func quizPrefersUnseenQuestionsOfThePersonsLevel() async throws {
    let store = QuizStub()
    let owner = UUID()
    let start = StartQuizUseCase(bank: PracticeBankStub(), repository: store) { $0 }
    let first = try await start.execute(area: .concurrency, ownerID: owner, level: .senior, language: "en")
    #expect(first.questions.count == PracticeRules.questionsPerQuiz)
    #expect(first.questions.prefix(2).allSatisfy { $0.difficulty == .advanced })
    try await store.save(attempt(owner, ids: first.questions.map(\.id)))
    let second = try await start.execute(area: .concurrency, ownerID: owner, level: nil, language: "en")
    #expect(Set(second.questions.prefix(2).map(\.id)).isDisjoint(with: first.questions.map(\.id)))
    #expect(PracticeRules.difficulty(for: .midLevel) == .intermediate)
    #expect(PracticeRules.difficulty(for: .beginner) == .introductory)
    await #expect(throws: AssessmentError.bankUnavailable) {
        try await start.execute(area: .designPatterns, ownerID: owner, level: .junior, language: "en")
    }
}

@Test func quizGradesOnlyExactAnswersAndSummarizesTheBest() async throws {
    let store = QuizStub()
    let owner = UUID()
    let quiz = try await StartQuizUseCase(bank: PracticeBankStub(), repository: store)
        .execute(area: .concurrency, ownerID: owner, level: .junior, language: "en")
    let submit = SubmitQuizUseCase(repository: store)
    var answers = Dictionary(uniqueKeysWithValues: quiz.questions.map { ($0.id, $0.correctOptionIDs) })
    answers[quiz.questions[0].id] = ["a", "b"]
    let failed = try await submit.execute(quiz, answers: [:], ownerID: owner)
    let passed = try await submit.execute(quiz, answers: answers, ownerID: owner)
    #expect(failed.score == 0 && !failed.isPassed)
    #expect(passed.score == 80 && passed.isPassed)
    #expect(QuizAttempt(ownerID: owner, area: .concurrency, questionIDs: [], correctCount: 0, completedAt: .now).score == 0)
    let summaries = try await ListQuizzesUseCase(repository: store).execute(ownerID: owner)
    #expect(summaries.count == KnowledgeArea.allCases.count)
    let summary = try #require(summaries.first { $0.id == .concurrency })
    #expect(summary.attemptCount == 2 && summary.bestScore == 80 && summary.isPassed)
    #expect(summaries.first { $0.area == .designPatterns }?.isPassed == false)
}

// MARK: - Achievements

@Test func achievementsStayLockedWithoutFacts() async throws {
    let achievements = try await achievementsUseCase(quizzes: QuizStub(), records: [], dates: [])
        .execute(ownerID: UUID())
    #expect(achievements.map(\.kind) == Achievement.Kind.allCases)
    #expect(achievements.allSatisfy { !$0.isUnlocked })
}

@Test func achievementsAreDerivedFromStoredFacts() async throws {
    let owner = UUID()
    let store = QuizStub()
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
    let day: TimeInterval = 86_400
    for (index, area) in KnowledgeArea.allCases.enumerated() {
        let date = Date(timeIntervalSince1970: day * Double(index / 3))
        try await store.save(attempt(owner, area: area, ids: ["q"], correct: 1, date: date))
    }
    let dates = (0..<10).map { Date(timeIntervalSince1970: Double($0)) }
    let achievements = try await achievementsUseCase(quizzes: store, records: [record(owner)], dates: dates)
        .execute(ownerID: owner, calendar: calendar)
    #expect(achievements.allSatisfy { $0.isUnlocked })
    #expect(achievements.first { $0.id == .tenConversations }?.unlockedAt == dates[9])
    #expect(achievements.first { $0.id == .threeDayStreak }?.unlockedAt == Date(timeIntervalSince1970: day * 2))
}

@Test func aGapBreaksTheStreak() async throws {
    let owner = UUID()
    let store = QuizStub()
    for day in [0, 1, 3, 4] {
        try await store.save(attempt(owner, ids: ["q"], correct: 0, date: Date(timeIntervalSince1970: Double(day) * 86_400)))
    }
    let achievements = try await achievementsUseCase(quizzes: store, records: [], dates: [.now])
        .execute(ownerID: owner)
    #expect(achievements.first { $0.id == .threeDayStreak }?.isUnlocked == false)
    #expect(achievements.first { $0.id == .firstConversation }?.isUnlocked == true)
    #expect(achievements.first { $0.id == .tenConversations }?.isUnlocked == false)
}

// MARK: - Fixtures

private func attempt(
    _ owner: UUID,
    area: KnowledgeArea = .concurrency,
    ids: [String],
    correct: Int = 0,
    date: Date = .now
) -> QuizAttempt {
    .init(ownerID: owner, area: area, questionIDs: ids, correctCount: correct, completedAt: date)
}

private func record(_ owner: UUID) -> AssessmentRecord {
    .init(result: .init(assessmentID: UUID(), assessmentVersion: "1", estimatedLevel: .junior, overallScore: 50,
                        confidence: .low, completedAt: .now, dimensions: [:], knowledgeAreas: [],
                        recommendedLearningTopics: []),
          answers: [], ownerID: owner)
}

private func achievementsUseCase(
    quizzes: QuizStub,
    records: [AssessmentRecord],
    dates: [Date]
) -> GetAchievementsUseCase {
    .init(quizzes: quizzes, assessments: RecordsStub(stored: records), conversations: DatedConversations(dates: dates))
}

private actor QuizStub: QuizRepository {
    private var stored: [QuizAttempt] = []
    func attempts(ownerID: UUID) -> [QuizAttempt] { stored.filter { $0.ownerID == ownerID } }
    func save(_ attempt: QuizAttempt) { stored.append(attempt) }
}

private struct RecordsStub: AssessmentRepository {
    let stored: [AssessmentRecord]
    func records() -> [AssessmentRecord] { stored }
    func upsert(_ record: AssessmentRecord) {}
}

private struct DatedConversations: ConversationRepository {
    let dates: [Date]
    func conversations(ownerID: UUID) -> [Conversation] {
        dates.map { .init(ownerID: ownerID, title: "t", createdAt: $0, updatedAt: $0) }
    }
    func messages(conversationID: UUID) -> [ChatMessage] { [] }
    func save(_ conversation: Conversation, appending messages: [ChatMessage]) {}
    func delete(conversationID: UUID) {}
}

private struct PracticeBankStub: QuestionBankRepository {
    func bank(language: String) -> QuestionBank {
        let levels: [QuestionDifficulty] = [.introductory, .introductory, .introductory, .introductory,
                                            .intermediate, .intermediate, .intermediate, .intermediate,
                                            .advanced, .advanced]
        let options = ["a", "b", "c", "d"].map { AssessmentOption(id: $0, text: "Option \($0)") }
        return .init(version: "1", questions: levels.enumerated().map { index, difficulty in
            AssessmentQuestion(id: "q\(index)", area: .concurrency, difficulty: difficulty, topic: "t",
                               statement: "s", context: "c", options: options, correctOptionIDs: ["a"],
                               explanation: "e")
        })
    }
}
