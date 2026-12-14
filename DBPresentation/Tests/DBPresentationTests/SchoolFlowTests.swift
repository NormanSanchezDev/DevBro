//
//  SchoolFlowTests.swift
//  DBPresentationTests
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Foundation
import SwiftUI
import Testing
@testable import DBPresentation

private actor SchoolStub: CurriculumRepository, LessonTutorRepository, LevelProgressRepository,
    LevelProgressRemoteRepository {
    private var stored: [LevelProgress] = []
    private let course: Course?
    private let failsSaving: Bool

    init(blueprint: ExerciseBlueprint = .order(steps: SchoolStub.steps, sample: 2), failsSaving: Bool = false,
         isAvailable: Bool = true) {
        course = isAvailable ? Course(id: .programmingFoundations, levels: (1...2).map { order in
            CourseLevel(
                id: "level-\(order)", courseID: .programmingFoundations, order: order, difficulty: .easy,
                title: "Level \(order)", topic: "Topic", objectives: [], keyIdeas: ["Idea"], blueprint: blueprint
            )
        }) : nil
        self.failsSaving = failsSaving
    }

    static let steps = [ExercisePiece(id: "a", text: "First"), ExercisePiece(id: "b", text: "Second")]

    func course(_ id: CourseID, language: String) throws -> Course {
        guard let course else { throw SchoolError.curriculumUnavailable }
        return course
    }

    func explain(_ request: LessonRequest) -> LessonExplanation {
        LessonExplanation(
            sentences: ["Sentence"], analogy: "Analogy", example: "Example",
            illustrations: LessonSymbol.allCases.prefix(3).map { .init(symbol: $0, caption: "Caption") },
            mission: "Mission", source: .teacher
        )
    }

    func records() -> [LevelProgress] { stored }

    func upsert(_ progress: LevelProgress) throws {
        if failsSaving { throw SchoolError.curriculumUnavailable }
        stored.removeAll { $0.levelID == progress.levelID }
        stored.append(progress)
    }

    func submit(_ progress: LevelProgress) {}
    func all(for userID: UUID) -> [LevelProgress] { [] }

    nonisolated var useCases: SchoolUseCases {
        SchoolUseCases(curriculum: self, tutor: self, progress: self, remote: self)
    }
}

@MainActor
struct SchoolFlowTests {
    private let user = AuthUser.preview

    private func exerciseModel(
        blueprint: ExerciseBlueprint,
        stub: SchoolStub? = nil,
        router: SchoolRouter = SchoolRouter()
    ) async throws -> ExerciseViewModel {
        let stub = stub ?? SchoolStub(blueprint: blueprint)
        let level = try await stub.course(.programmingFoundations, language: "en").levels[0]
        let lesson = try await stub.useCases.start.execute(
            .init(level: level, learnerLevel: nil, language: "en")
        )
        return ExerciseViewModel(lesson: lesson, user: user, router: router, school: stub.useCases)
    }

    @Test func homeLearnCardOpensTheSchool() {
        let router = MainRouter()
        let home = HomeViewModel(
            user: user, session: .preview(root: .main), router: router,
            assessments: AppDependencies.preview.assessment.get
        )
        home.open(.learnProgramming)
        #expect(router.isShowingSchool)
        #expect(router.tab == .home)
    }

    @Test func routerReturnsToTheCoursePath() {
        let router = SchoolRouter()
        router.push(.course(.dataScience))
        router.push(.course(.dataScience))
        router.push(.lesson(PreviewRepository.level))
        router.push(.exercise(PreviewRepository.lesson))
        #expect(router.path.count == 3)
        router.popToCourse()
        #expect(router.current == .course(.dataScience))
        router.pop()
        router.push(.lesson(PreviewRepository.level))
        router.popToRoot()
        #expect(router.path.isEmpty)
    }

    @Test func everyCourseHasACardThatOpensItsPath() {
        let router = SchoolRouter()
        let model = SchoolViewModel(router: router)
        #expect(model.uiState.cards.map(\.course) == CourseID.allCases)
        for card in model.uiState.cards {
            #expect(SchoolCard(card.course) == card)
            #expect(card.model.artwork?.symbols.count == 3)
        }
        model.open(.dataEngineering)
        #expect(router.current == .course(.dataEngineering))
    }

    @Test func pathShowsStatesAndOpensOnlyUnlockedLevels() async {
        let router = SchoolRouter()
        let stub = SchoolStub()
        let model = CoursePathViewModel(
            course: .programmingFoundations, user: user, router: router, school: stub.useCases
        )
        await model.load(language: "en")
        #expect(model.nodes.map(\.state) == [.current, .locked])
        model.open("level-2")
        model.open("missing")
        #expect(router.path.isEmpty)
        model.open("level-1")
        #expect(router.path.count == 1)
    }

    @Test func pathReportsAnUnreadableCurriculum() async {
        let model = CoursePathViewModel(
            course: .dataScience, user: user, router: SchoolRouter(),
            school: SchoolStub(isAvailable: false).useCases
        )
        await model.load(language: "en")
        #expect(model.hasFailed && model.nodes.isEmpty)
    }

    @Test func lessonIsPreparedOnceAndLeadsToItsExercise() async throws {
        let router = SchoolRouter()
        let stub = SchoolStub()
        let level = try await stub.course(.programmingFoundations, language: "en").levels[0]
        let model = LessonViewModel(
            level: level, user: user, router: router, school: stub.useCases,
            assessments: AppDependencies.preview.assessment.get
        )
        model.practice()
        #expect(router.path.isEmpty)
        await model.load(language: "en")
        let lesson = try #require(model.lesson)
        await model.load(language: "en")
        #expect(model.lesson == lesson)
        model.practice()
        #expect(router.current == .exercise(lesson))
    }

    @Test func orderExercisePassesOnlyInTheRightOrderAndReturnsToThePath() async throws {
        let router = SchoolRouter()
        router.push(.course(.programmingFoundations))
        router.push(.lesson(PreviewRepository.level))
        let model = try await exerciseModel(blueprint: .order(steps: SchoolStub.steps, sample: 2), router: router)
        #expect(!model.canCheck && model.groups.isEmpty)
        await model.check()
        #expect(model.feedback == nil)

        model.place("b")
        model.place("b")
        model.place("a")
        #expect(model.chosenSteps.map(\.id) == ["b", "a"] && model.remainingSteps.isEmpty)
        await model.check()
        #expect(model.feedback == .retry && model.wrongIDs == ["a", "b"])
        model.acknowledge()
        #expect(router.path.count == 2)

        model.remove("b")
        model.place("b")
        await model.check()
        #expect(model.feedback == .passed)
        model.acknowledge()
        #expect(router.current == .course(.programmingFoundations))
    }

    @Test func classifyExerciseNeedsEveryItemInItsCategory() async throws {
        let model = try await exerciseModel(blueprint: .classify(
            categories: [.init(id: "x", text: "X"), .init(id: "y", text: "Y")],
            items: [.init(id: "1", text: "One", categoryID: "x"), .init(id: "2", text: "Two", categoryID: "y")],
            sample: 2
        ))
        #expect(model.remainingSteps.isEmpty && model.chosenSteps.isEmpty)
        model.pick("x", for: "1")
        #expect(!model.canCheck)
        model.pick("x", for: "2")
        await model.check()
        #expect(model.wrongIDs == ["2"])
        model.pick("y", for: "2")
        #expect(model.wrongIDs.isEmpty)
        await model.check()
        #expect(model.feedback == .passed)
    }

    @Test func savingFailureIsReportedInADialog() async throws {
        let blueprint = ExerciseBlueprint.choice(
            questions: [.init(id: "q", prompt: "Q", options: [.init(id: "0", text: "A")], correctOptionID: "0")],
            sample: 1
        )
        let model = try await exerciseModel(
            blueprint: blueprint, stub: SchoolStub(blueprint: blueprint, failsSaving: true)
        )
        model.pick("0", for: "q")
        await model.check()
        #expect(model.feedback == .failed)
    }

    @Test func schoolScreensRender() async throws {
        let dependencies = AppDependencies.preview
        let stub = SchoolStub()
        let level = try await stub.course(.programmingFoundations, language: "en").levels[0]
        let path = CoursePathViewModel(
            course: .programmingFoundations, user: user, router: SchoolRouter(), school: stub.useCases
        )
        await path.load(language: "en")
        let lesson = LessonViewModel(
            level: level, user: user, router: SchoolRouter(), school: stub.useCases,
            assessments: dependencies.assessment.get
        )
        await lesson.load(language: "en")
        let exercise = try await exerciseModel(blueprint: .order(steps: SchoolStub.steps, sample: 2))
        exercise.place("a")
        let choice = try await exerciseModel(blueprint: .choice(
            questions: [.init(id: "q", prompt: "Q", options: [.init(id: "0", text: "A")], correctOptionID: "1")],
            sample: 1
        ))
        choice.pick("0", for: "q")
        await choice.check()

        try render(SchoolView(viewModel: .init(router: SchoolRouter())))
        try render(CoursePathView(viewModel: path))
        try render(LessonView(viewModel: lesson))
        try render(ExerciseView(viewModel: exercise))
        try render(ExerciseView(viewModel: choice))
        try render(SchoolContainerView(viewModel: .init(user: user), dependencies: dependencies))
    }

    private func render(_ view: some View) throws {
        let renderer = ImageRenderer(content: view.frame(width: 320, height: 568))
        #expect(try #require(renderer.cgImage).width == 320)
    }
}
