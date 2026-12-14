//
//  SchoolTests.swift
//  DBDomainTests
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Foundation
import Testing

private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return value ^ (value >> 31)
    }
}

private enum Sample {
    static let steps = (1...5).map { ExercisePiece(id: "s\($0)", text: "Step \($0)") }
    static let categories = [ExercisePiece(id: "a", text: "A"), ExercisePiece(id: "b", text: "B")]
    static let items = (1...6).map {
        ClassifiableItem(id: "i\($0)", text: "Item \($0)", categoryID: $0 == 6 ? "b" : "a")
    }
    static let questions = (1...3).map {
        ChoiceQuestion(
            id: "q\($0)", prompt: "Q\($0)",
            options: [.init(id: "x", text: "X"), .init(id: "y", text: "Y")], correctOptionID: "x"
        )
    }

    static func level(_ order: Int, blueprint: ExerciseBlueprint = .order(steps: steps, sample: 3)) -> CourseLevel {
        CourseLevel(
            id: "level-\(order)", courseID: .programmingFoundations, order: order, difficulty: .easy,
            title: "Title", topic: "Topic", objectives: ["Objective"], keyIdeas: ["Idea"], blueprint: blueprint
        )
    }

    static let course = Course(id: .programmingFoundations, levels: [level(2), level(1), level(3)])
}

private struct Curriculum: CurriculumRepository {
    func course(_ id: CourseID, language: String) async throws -> Course { Sample.course }
}

private struct Tutor: LessonTutorRepository {
    var error: (any Error)?

    func explain(_ request: LessonRequest) async throws -> LessonExplanation {
        if let error { throw error }
        return LessonExplanation(sentences: ["Hello"], source: .teacher)
    }
}

private actor ProgressStore: LevelProgressRepository {
    private(set) var stored: [LevelProgress]

    init(_ stored: [LevelProgress] = []) { self.stored = stored }

    func records() -> [LevelProgress] { stored }

    func upsert(_ progress: LevelProgress) {
        stored.removeAll { $0.userID == progress.userID && $0.levelID == progress.levelID }
        stored.append(progress)
    }
}

private actor Remote: LevelProgressRemoteRepository {
    private(set) var submitted: [LevelProgress] = []
    private let existing: [LevelProgress]
    private let failure: (any Error)?

    init(existing: [LevelProgress] = [], failure: (any Error)? = nil) {
        self.existing = existing
        self.failure = failure
    }

    func submit(_ progress: LevelProgress) throws {
        if let failure { throw failure }
        submitted.append(progress)
    }

    func all(for userID: UUID) -> [LevelProgress] { existing }
}

struct SchoolTests {
    private let userID = UUID()

    private func progress(_ level: String, status: LevelSyncStatus = .pending) -> LevelProgress {
        LevelProgress(
            userID: userID, courseID: .programmingFoundations, levelID: level,
            completedAt: .distantPast, syncStatus: status
        )
    }

    @Test(arguments: 0..<20)
    func orderKeepsRelativeOrderAndNeverComesSolved(seed: UInt64) throws {
        var generator = SeededGenerator(state: seed)
        let exercise = ExerciseBuilder.exercise(
            from: .order(steps: Sample.steps, sample: 3), using: &generator
        )
        guard case .order(let steps, let solution) = exercise else {
            Issue.record("Expected an order exercise")
            return
        }
        #expect(steps.count == 3)
        #expect(solution == solution.sorted())
        #expect(steps.map(\.id) != solution)
        #expect(Set(steps.map(\.id)) == Set(solution))
    }

    @Test(arguments: 0..<20)
    func classifyKeepsEveryCategory(seed: UInt64) throws {
        var generator = SeededGenerator(state: seed)
        let exercise = ExerciseBuilder.exercise(
            from: .classify(categories: Sample.categories, items: Sample.items, sample: 4), using: &generator
        )
        guard case .classify(_, let items) = exercise else {
            Issue.record("Expected a classify exercise")
            return
        }
        #expect(items.count == 4)
        #expect(Set(items.map(\.categoryID)) == ["a", "b"])
    }

    @Test func choiceSamplesQuestionsKeepingTheirAnswer() {
        var generator = SeededGenerator(state: 1)
        let exercise = ExerciseBuilder.exercise(
            from: .choice(questions: Sample.questions, sample: 2), using: &generator
        )
        guard case .choice(let questions) = exercise else {
            Issue.record("Expected a choice exercise")
            return
        }
        #expect(questions.count == 2)
        #expect(questions.allSatisfy { $0.correctOptionID == "x" && $0.options.count == 2 })
    }

    @Test func evaluatorPassesOnlyWhenEverythingIsRight() {
        let order = Exercise.order(steps: Sample.steps, solution: ["s1", "s2"])
        #expect(ExerciseEvaluator.evaluate(.order(["s1", "s2"]), for: order).isPassed)
        #expect(ExerciseEvaluator.evaluate(.order(["s2", "s1"]), for: order).wrongIDs == ["s1", "s2"])
        #expect(ExerciseEvaluator.evaluate(.order(["s1"]), for: order).wrongIDs == ["s2"])

        let classify = Exercise.classify(categories: Sample.categories, items: Array(Sample.items.suffix(2)))
        #expect(ExerciseEvaluator.evaluate(.classify(["i5": "a", "i6": "b"]), for: classify).isPassed)
        #expect(ExerciseEvaluator.evaluate(.classify(["i5": "a"]), for: classify).wrongIDs == ["i6"])

        let choice = Exercise.choice(questions: Sample.questions)
        #expect(ExerciseEvaluator.evaluate(.choice(["q1": "x", "q2": "x", "q3": "x"]), for: choice).isPassed)
        #expect(ExerciseEvaluator.evaluate(.choice(["q1": "y", "q2": "x", "q3": "x"]), for: choice).wrongIDs == ["q1"])

        #expect(!ExerciseEvaluator.evaluate(.choice([:]), for: order).isPassed)
        #expect(!ExerciseEvaluator.evaluate(.order([]), for: .order(steps: [], solution: [])).isPassed)
    }

    @Test func pathOpensOneLevelAtATime() async throws {
        let useCase = GetCoursePathUseCase(
            curriculum: Curriculum(), progress: ProgressStore([progress("level-1")])
        )
        let steps = try await useCase.execute(.programmingFoundations, for: userID, language: "en")
        #expect(steps.map(\.id) == ["level-1", "level-2", "level-3"])
        #expect(steps.map(\.state) == [.completed, .current, .locked])
        let other = try await useCase.execute(.programmingFoundations, for: UUID(), language: "en")
        #expect(other.map(\.state) == [.current, .locked, .locked])
    }

    @Test func lessonUsesTheTutorAndFallsBackToTheCurriculum() async throws {
        let request = LessonRequest(level: Sample.level(1), learnerLevel: nil, language: "en")
        let taught = try await StartLessonUseCase(tutor: Tutor()).execute(request)
        #expect(taught.explanation.source == .teacher)

        let failing = StartLessonUseCase(tutor: Tutor(error: SchoolError.curriculumUnavailable))
        let fallback = try await failing.execute(request)
        #expect(fallback.explanation.source == .curriculum)
        #expect(fallback.explanation.sentences == ["Idea"])

        await #expect(throws: CancellationError.self) {
            _ = try await StartLessonUseCase(tutor: Tutor(error: CancellationError())).execute(request)
        }
    }

    @Test func passingRecordsTheLevelOnce() async throws {
        let store = ProgressStore()
        let useCase = SubmitExerciseUseCase(progress: store)
        let lesson = Lesson(
            level: Sample.level(1),
            explanation: .init(sentences: [], source: .curriculum),
            exercise: .order(steps: Sample.steps, solution: ["s1"])
        )
        #expect(try await !useCase.execute(.order(["s2"]), for: lesson, userID: userID).isPassed)
        #expect(await store.stored.isEmpty)
        _ = try await useCase.execute(.order(["s1"]), for: lesson, userID: userID, now: .distantPast)
        _ = try await useCase.execute(.order(["s1"]), for: lesson, userID: userID, now: .distantFuture)
        #expect(await store.stored.map(\.completedAt) == [.distantPast])
    }

    @Test func synchronizationUploadsPendingAndBringsRemote() async throws {
        let store = ProgressStore([progress("level-1")])
        let remote = Remote(existing: [progress("level-1", status: .synced), progress("level-2", status: .synced)])
        let useCase = SyncLevelProgressUseCase(repository: store, remote: remote)
        #expect(try await useCase.execute(for: userID))
        #expect(await remote.submitted.map(\.levelID) == ["level-1"])
        #expect(await store.stored.count == 2)
        #expect(await store.stored.allSatisfy { $0.syncStatus == .synced })
    }

    @Test func synchronizationKeepsPendingWhenUploadFails() async throws {
        let store = ProgressStore([progress("level-1")])
        let failing = SyncLevelProgressUseCase(
            repository: store, remote: Remote(failure: SchoolError.curriculumUnavailable)
        )
        #expect(try await !failing.execute(for: userID))
        #expect(await store.stored.first?.syncStatus == .pending)

        let cancelled = SyncLevelProgressUseCase(repository: store, remote: Remote(failure: CancellationError()))
        await #expect(throws: CancellationError.self) {
            _ = try await cancelled.execute(for: userID)
        }
    }
}
