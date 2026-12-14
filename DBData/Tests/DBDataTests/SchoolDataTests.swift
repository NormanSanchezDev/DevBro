//
//  SchoolDataTests.swift
//  DBDataTests
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBCore
@testable import DBData
import DBDomain
import Foundation
import Testing

private final class MemoryFile: AssessmentLocalDataSource, @unchecked Sendable {
    var data: Data?
    var quarantined = 0

    func read() throws -> Data? { data }
    func write(_ data: Data) throws { self.data = data }
    func quarantine() throws { quarantined += 1 }
}

private actor RowStore: LevelProgressRemoteDataSource {
    private(set) var stored: [LevelProgressRow] = []

    func insert(_ row: LevelProgressRow) { stored.append(row) }
    func rows(userID: UUID) -> [LevelProgressRow] { stored.filter { $0.userID == userID } }
}

struct SchoolDataTests {
    private func level() async throws -> CourseLevel {
        try await BundledCurriculumRepository().course(.programmingFoundations, language: "en").levels[0]
    }

    @Test(arguments: CourseID.allCases, ["en", "es"])
    func everyCourseHasFiveSolvableLevels(course: CourseID, language: String) async throws {
        let loaded = try await BundledCurriculumRepository().course(course, language: language)
        #expect(loaded.levels.map(\.order) == [1, 2, 3, 4, 5])
        for level in loaded.levels {
            #expect(!level.title.isEmpty && !level.keyIdeas.isEmpty && !level.objectives.isEmpty)
            guard let blueprint = level.blueprint else {
                #expect(level.guide?.isConsistent == true, "\(level.id)")
                continue
            }
            var generator = SystemRandomNumberGenerator()
            let exercise = ExerciseBuilder.exercise(from: blueprint, using: &generator)
            let answer: ExerciseAnswer = switch exercise {
            case .order(_, let solution): .order(solution)
            case .classify(_, let items):
                .classify(Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0.categoryID) }))
            case .choice(let questions):
                .choice(Dictionary(uniqueKeysWithValues: questions.map { ($0.id, $0.correctOptionID) }))
            }
            #expect(ExerciseEvaluator.evaluate(answer, for: exercise).isPassed, "\(level.id)")
        }
    }

    @Test func levelIdentifiersAreUniqueAcrossCourses() async throws {
        var identifiers: [String] = []
        for course in CourseID.allCases {
            identifiers += try await BundledCurriculumRepository().course(course, language: "en").levels.map(\.id)
        }
        #expect(Set(identifiers).count == identifiers.count)
    }

    @Test(arguments: [
        nil,
        "not json",
        "[]",
        #"[{"id":"x","difficulty":"easy","en":{"title":"t","topic":"t","objectives":[],"ideas":[]},"es":{"title":"t","topic":"t","objectives":[],"ideas":[]},"exercise":{"kind":"order","sample":3,"steps":[]}}]"#
    ] as [String?])
    func damagedCurriculumIsRejected(content: String?) async {
        let repository = BundledCurriculumRepository { _ in content.map { Data($0.utf8) } }
        await #expect(throws: SchoolError.curriculumUnavailable) {
            _ = try await repository.course(.dataScience, language: "en")
        }
    }

    private func foundations(_ language: String) async throws -> [LessonGuide] {
        try await BundledCurriculumRepository().course(.programmingFoundations, language: language)
            .levels.compactMap(\.guide)
    }

    private func solution(of activity: LessonActivity) -> ActivityResponse {
        switch activity.interaction {
        case .choice(_, let correctID):
            .choice(correctID)
        case .arrange(_, let slots, _):
            .arrange(Dictionary(uniqueKeysWithValues: slots.map { ($0.id, $0.answerID) }))
        }
    }

    @Test func foundationsGuidesSayTheSameInBothLanguages() async throws {
        let english = try await foundations("en")
        let spanish = try await foundations("es")
        #expect(english.count == 5 && spanish.count == 5)
        for (en, es) in zip(english, spanish) {
            let pairs = zip(en.challenges + [en.check].compactMap { $0 }, es.challenges + [es.check].compactMap { $0 })
            #expect(en.challenges.map(\.id) == es.challenges.map(\.id))
            #expect(en.examples.map { $0.trace.map(\.line) } == es.examples.map { $0.trace.map(\.line) })
            for (first, second) in pairs {
                #expect(solution(of: first) == solution(of: second), "\(first.id)")
                #expect(ActivityEvaluator.evaluate(solution(of: first), for: first).isCorrect)
                guard case .choice(let options, let correctID) = first.interaction else { continue }
                for option in options where option.id != correctID {
                    #expect(!option.feedback.isEmpty, "\(first.id) \(option.id)")
                }
            }
        }
    }

    @Test func loopLessonTeachesForAndWhileWithItsThreeChallenges() async throws {
        let guide = try await foundations("es")[3]
        #expect(guide.examples.map(\.id) == ["for", "while"])
        #expect(guide.challenges.map(\.kind) == [.arrange, .complete, .decide])
        let build = guide.challenges[0]
        let solved = ActivityEvaluator.code(of: build, with: solution(of: build))
        #expect(solved == "for (let i = 0; i < 5; i++) {\n  lanzarBolaDeFuego();\n}")
        let offByOne = ActivityResponse.arrange(
            ["start": "init", "condition": "lessEqual", "update": "increment", "action": "fire"]
        )
        #expect(ActivityEvaluator.evaluate(offByOne, for: build).wrongSlotIDs == ["condition"])
        #expect(!ActivityEvaluator.evaluate(.choice("six"), for: guide.challenges[1]).isCorrect)
        #expect(!ActivityEvaluator.evaluate(.choice("zero"), for: guide.challenges[2]).isCorrect)
    }

    @Test(arguments: ["not json", #"{"en":{"definition":[],"concepts":[],"examples":[],"challenges":[],"summary":[]},"es":{"definition":[],"concepts":[],"examples":[],"challenges":[],"summary":[]}}"#])
    func damagedGuideRejectsTheCourse(content: String) async {
        let repository = BundledCurriculumRepository(
            file: { _ in Data(#"[{"id":"x","difficulty":"easy","en":{"title":"t","topic":"t","objectives":[],"ideas":[]},"es":{"title":"t","topic":"t","objectives":[],"ideas":[]}}]"#.utf8) },
            guide: { _ in Data(content.utf8) }
        )
        await #expect(throws: SchoolError.curriculumUnavailable) {
            _ = try await repository.course(.dataScience, language: "en")
        }
    }

    @Test func levelWithoutGuideNorExerciseIsRejected() async {
        let repository = BundledCurriculumRepository(
            file: { _ in Data(#"[{"id":"x","difficulty":"easy","en":{"title":"t","topic":"t","objectives":[],"ideas":[]},"es":{"title":"t","topic":"t","objectives":[],"ideas":[]}}]"#.utf8) }
        )
        await #expect(throws: SchoolError.curriculumUnavailable) {
            _ = try await repository.course(.dataScience, language: "es")
        }
    }

    @Test func teacherReceivesOnlyTheLevelMaterial() async throws {
        let level = try await level()
        let repository = BroIntelligenceTutorRepository { brief in
            TeacherLesson(
                explanation: [" \(brief.language) ", ""],
                analogy: brief.learner,
                example: " ",
                scene: [.init(symbol: .recipe, caption: brief.title), .init(symbol: .box, caption: "")],
                mission: brief.facts.joined()
            )
        }
        for learner in [nil, DeveloperKnowledgeLevel.junior, .senior] {
            let explanation = try await repository.explain(
                .init(level: level, learnerLevel: learner, language: "es-MX")
            )
            #expect(explanation.sentences == ["Spanish"])
            #expect(explanation.example == nil)
            #expect(explanation.illustrations == [.init(symbol: .recipe, caption: level.title)])
            #expect(explanation.source == .teacher)
        }
    }

    @Test func emptyLessonIsAFailure() async throws {
        let level = try await level()
        let repository = BroIntelligenceTutorRepository { _ in
            TeacherLesson(explanation: [" "], analogy: "", example: "", scene: [], mission: "")
        }
        await #expect(throws: (any Error).self) {
            _ = try await repository.explain(.init(level: level, learnerLevel: nil, language: "en"))
        }
    }

    @Test func teacherSymbolsAllHaveALessonDrawing() {
        #expect(TeacherSymbol.allCases.map(\.rawValue) == LessonSymbol.allCases.map(\.rawValue))
    }

    @Test func progressIsStoredPerAccountAndLevelAndSurvivesDamage() async throws {
        let file = MemoryFile()
        let repository = LevelProgressRepositoryImpl(source: file)
        #expect(try await repository.records().isEmpty)
        var progress = LevelProgress(
            userID: UUID(), courseID: .dataScience, levelID: "science-1", completedAt: .distantPast
        )
        try await repository.upsert(progress)
        progress.syncStatus = .synced
        try await repository.upsert(progress)
        #expect(try await repository.records() == [progress])

        file.data = Data("broken".utf8)
        #expect(try await repository.records().isEmpty)
        #expect(file.quarantined == 1)
    }

    @Test func remoteRowsRoundTripAndSkipUnknownCourses() async throws {
        let store = RowStore()
        let repository = LevelProgressRemoteRepositoryImpl(source: store)
        let progress = LevelProgress(
            userID: UUID(), courseID: .dataEngineering, levelID: "engineering-1", completedAt: .distantPast
        )
        try await repository.submit(progress)
        let unknown = try JSONDecoder().decode(
            LevelProgressRow.self,
            from: Data(#"{"user_id":"\#(progress.userID)","course_id":"cooking","level_id":"c","completed_at":0}"#.utf8)
        )
        await store.insert(unknown)
        let loaded = try await repository.all(for: progress.userID)
        #expect(loaded.map(\.levelID) == ["engineering-1"])
        #expect(loaded.first?.syncStatus == .synced)
    }
}
