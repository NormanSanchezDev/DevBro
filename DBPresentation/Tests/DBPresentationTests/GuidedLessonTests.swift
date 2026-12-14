//
//  GuidedLessonTests.swift
//  DBPresentationTests
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Foundation
import SwiftUI
import Testing
@testable import DBPresentation

private struct BrokenSchool: CurriculumRepository, LessonTutorRepository, LevelProgressRepository,
    LevelProgressRemoteRepository {
    func course(_ id: CourseID, language: String) throws -> Course { throw SchoolError.curriculumUnavailable }
    func explain(_ request: LessonRequest) throws -> LessonExplanation { throw SchoolError.curriculumUnavailable }
    func records() throws -> [LevelProgress] { [] }
    func upsert(_ progress: LevelProgress) throws { throw SchoolError.curriculumUnavailable }
    func submit(_ progress: LevelProgress) {}
    func all(for userID: UUID) -> [LevelProgress] { [] }

    var useCases: SchoolUseCases {
        SchoolUseCases(curriculum: self, tutor: self, progress: self, remote: self)
    }
}

@MainActor
struct GuidedLessonTests {
    private let question = LessonActivity(
        id: "check", kind: .predict, title: "Check", mission: "Count.", instructions: "Tap.",
        code: "i < ___", explanation: "Two.",
        interaction: .choice(
            options: [.init(id: "1", text: "1", feedback: "No."), .init(id: "2", text: "2", feedback: "")],
            correctID: "2"
        )
    )

    private func model(
        school: SchoolUseCases = AppDependencies.preview.school,
        router: SchoolRouter = SchoolRouter()
    ) -> GuidedLessonViewModel {
        let guide = LessonGuide(
            definition: ["A loop repeats."], analogy: "A song.", concepts: PreviewRepository.guide.concepts,
            examples: [PreviewRepository.example], check: question,
            challenges: [PreviewRepository.arrangeActivity], summary: ["Loops repeat."]
        )
        return GuidedLessonViewModel(
            level: PreviewRepository.guidedLevel, guide: guide, user: .preview, router: router,
            school: school, assessments: AppDependencies.preview.assessment.get
        )
    }

    /// Leaves the lesson on its only challenge.
    private func reachChallenge(_ model: GuidedLessonViewModel) async {
        await model.advance()
        await model.advance()
        await model.advance()
        model.choose("2", in: question)
        await model.advance()
    }

    @Test func sectionsFollowTheGuideAndTheQuestionIsCorrectedAtOnce() async {
        let model = model()
        #expect(model.steps.count == 6 && model.step == .definition && !model.canGoBack)
        model.back()
        await model.advance()
        #expect(model.step == .concepts && model.canGoBack)
        model.back()
        await model.advance()
        await model.advance()
        await model.advance()
        #expect(model.step == .check(question) && !model.canContinue)
        await model.advance()
        #expect(model.step == .check(question))

        model.choose("1", in: question)
        #expect(model.progress(of: question).result?.feedback == "No." && model.canContinue)
        model.choose("2", in: question)
        #expect(model.progress(of: question).isSolved)
        model.choose("1", in: question)
        #expect(model.progress(of: question).choiceID == "2")
    }

    @Test func traceMovesOneStepAndStartsAgain() {
        let model = model()
        let example = PreviewRepository.example
        #expect(model.traceStep(of: example) == nil)
        model.advanceTrace(of: example)
        #expect(model.traceStep(of: example)?.position == 0)
        model.advanceTrace(of: example)
        #expect(model.traceStep(of: example)?.position == 0)
        model.advanceTrace(of: .init(id: "none", title: "", mission: "", code: "", explanation: []))
    }

    @Test func challengeHasToBeSolvedBeforeTheLevelIsStored() async {
        let router = SchoolRouter()
        router.push(.course(.programmingFoundations))
        router.push(.lesson(PreviewRepository.guidedLevel))
        let model = model(router: router)
        let activity = PreviewRepository.arrangeActivity
        await reachChallenge(model)
        #expect(model.step == .challenge(activity, number: 1))
        #expect(!model.canCheck(activity) && !model.canContinue)
        model.check(activity)
        #expect(model.progress(of: activity).result == nil)

        model.showHint(of: activity)
        model.select("jump", in: activity)
        #expect(model.progress(of: activity).selectedBlockID == "jump")
        model.select("jump", in: activity)
        #expect(model.progress(of: activity).selectedBlockID == nil)
        model.place("jump", in: "action", of: activity)
        model.remove(from: "action", of: activity)
        #expect(model.progress(of: activity).placements.isEmpty)
        model.place("jump", in: "action", of: activity)
        #expect(model.canCheck(activity) && model.progress(of: activity).showsHint)
        model.check(activity)
        #expect(model.progress(of: activity).isSolved && !model.canCheck(activity))

        await model.advance()
        #expect(model.step == .summary && model.completion == .saved)
        #expect(!model.canGoBack && !model.canContinue)
        model.finish()
        #expect(router.current == .course(.programmingFoundations))
    }

    @Test func savingAndTeacherFailuresAreReported() async {
        let model = model(school: BrokenSchool().useCases)
        await model.explain(language: "en")
        #expect(model.teacher == .failed)
        await reachChallenge(model)
        model.place("jump", in: "action", of: PreviewRepository.arrangeActivity)
        model.check(PreviewRepository.arrangeActivity)
        await model.advance()
        #expect(model.completion == .failed)
    }

    @Test func teacherExplainsOnDemand() async {
        let model = model()
        #expect(model.teacher == .idle)
        await model.explain(language: "en")
        #expect(model.teacher == .ready(PreviewRepository.lesson.explanation))
    }

    @Test func everySectionRenders() async throws {
        let model = model()
        let activity = PreviewRepository.arrangeActivity
        try render(GuidedLessonView(viewModel: model))
        await model.explain(language: "en")
        try render(LessonDefinitionSection(viewModel: model))
        try render(LessonConceptsSection(concepts: PreviewRepository.guide.concepts))
        try render(LessonExampleSection(example: PreviewRepository.example, viewModel: model))
        model.advanceTrace(of: PreviewRepository.example)
        try render(LessonExampleSection(example: PreviewRepository.example, viewModel: model))
        model.choose("1", in: question)
        try render(LessonActivitySection(activity: question, viewModel: model))
        model.showHint(of: activity)
        model.place("jump", in: "action", of: activity)
        try render(LessonActivitySection(activity: activity, viewModel: model))
        model.check(activity)
        try render(LessonActivitySection(activity: activity, viewModel: model))
        for completion in [GuidedLessonViewModel.Completion.saving, .saved, .failed] {
            try render(LessonSummarySection(summary: ["Done."], challenges: [activity], completion: completion))
        }
        for _ in 0..<model.steps.count {
            try render(GuidedLessonView(viewModel: model))
            if case .check(let check) = model.step { model.choose("2", in: check) }
            await model.advance()
        }
        try render(LessonDefinitionSection(viewModel: self.model(school: BrokenSchool().useCases)))
    }

    private func render(_ view: some View) throws {
        let renderer = ImageRenderer(content: view.frame(width: 320, height: 568))
        #expect(try #require(renderer.cgImage).width == 320)
    }
}
