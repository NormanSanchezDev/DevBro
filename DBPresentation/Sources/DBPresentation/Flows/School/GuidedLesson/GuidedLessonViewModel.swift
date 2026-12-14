//
//  GuidedLessonViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
final class GuidedLessonViewModel {
    /// The other explanation asked to Teacher.
    enum Teacher: Equatable {
        case idle
        case loading
        case ready(LessonExplanation)
        case failed
    }

    /// Whether the passed level has been stored.
    enum Completion {
        case saving
        case saved
        case failed
    }

    let uiState = GuidedLessonUI()
    let level: CourseLevel
    let guide: LessonGuide
    let card: SchoolCard
    let steps: [GuidedLessonStep]
    private(set) var index = 0
    private(set) var teacher = Teacher.idle
    private(set) var completion: Completion?
    private var activities: [String: ActivityProgress] = [:]
    private var traces: [String: Int] = [:]
    private let user: AuthUser
    private let router: SchoolRouter
    private let school: SchoolUseCases
    private let assessments: GetAssessmentUseCase

    // MARK: - Initializer
    init(
        level: CourseLevel,
        guide: LessonGuide,
        user: AuthUser,
        router: SchoolRouter,
        school: SchoolUseCases,
        assessments: GetAssessmentUseCase
    ) {
        self.level = level
        self.guide = guide
        card = SchoolCard(level.courseID)
        steps = GuidedLessonStep.steps(of: guide)
        self.user = user
        self.router = router
        self.school = school
        self.assessments = assessments
    }

    var step: GuidedLessonStep { steps[index] }

    var canGoBack: Bool { index > 0 && step != .summary }

    var canContinue: Bool {
        switch step {
        case .definition, .concepts, .example: true
        case .check(let activity): progress(of: activity).result != nil
        case .challenge(let activity, _): progress(of: activity).isSolved
        case .summary: false
        }
    }

    func progress(of activity: LessonActivity) -> ActivityProgress {
        activities[activity.id] ?? ActivityProgress()
    }

    func canCheck(_ activity: LessonActivity) -> Bool {
        let progress = progress(of: activity)
        return progress.result == nil && progress.response(to: activity) != nil
    }

    // MARK: - Navigation
    func advance() async {
        guard canContinue else { return }
        index += 1
        if step == .summary { await complete() }
    }

    func back() {
        guard canGoBack else { return }
        index -= 1
    }

    /// Stores the level once every challenge is solved.
    func complete() async {
        completion = .saving
        let solved = Set(guide.challenges.filter { progress(of: $0).isSolved }.map(\.id))
        do {
            let isSaved = try await school.complete.execute(level, solved: solved, userID: user.id)
            completion = isSaved ? .saved : .failed
        } catch {
            completion = .failed
        }
    }

    func finish() {
        router.popToCourse()
    }

    // MARK: - Activities

    /// The question of the explanation is corrected as soon as it is answered.
    func choose(_ optionID: String, in activity: LessonActivity) {
        update(activity) { $0.choiceID = optionID }
        if step == .check(activity) { check(activity) }
    }

    func select(_ blockID: String, in activity: LessonActivity) {
        update(activity) { $0.selectedBlockID = $0.selectedBlockID == blockID ? nil : blockID }
    }

    func place(_ blockID: String, in slotID: String, of activity: LessonActivity) {
        update(activity) { progress in
            progress.placements = progress.placements.filter { $0.value != blockID }
            progress.placements[slotID] = blockID
            progress.selectedBlockID = nil
        }
    }

    func remove(from slotID: String, of activity: LessonActivity) {
        update(activity) { $0.placements[slotID] = nil }
    }

    func check(_ activity: LessonActivity) {
        guard let response = progress(of: activity).response(to: activity) else { return }
        activities[activity.id, default: .init()].result = ActivityEvaluator.evaluate(response, for: activity)
    }

    func showHint(of activity: LessonActivity) {
        activities[activity.id, default: .init()].showsHint = true
    }

    /// A change clears the previous correction. A solved activity no longer changes.
    private func update(_ activity: LessonActivity, _ change: (inout ActivityProgress) -> Void) {
        var progress = progress(of: activity)
        guard !progress.isSolved else { return }
        change(&progress)
        progress.result = nil
        activities[activity.id] = progress
    }

    // MARK: - Trace
    func traceStep(of example: CodeExample) -> (position: Int, step: TraceStep)? {
        traces[example.id].map { ($0, example.trace[$0]) }
    }

    /// Starts the execution, moves it one step or starts it again after the last one.
    func advanceTrace(of example: CodeExample) {
        guard !example.trace.isEmpty else { return }
        traces[example.id] = traces[example.id].map { ($0 + 1) % example.trace.count } ?? 0
    }

    // MARK: - Teacher
    func explain(language: String) async {
        guard teacher != .loading else { return }
        teacher = .loading
        let learnerLevel = try? await assessments.latest(for: user.id)?.result.estimatedLevel
        do {
            teacher = .ready(try await school.explain.execute(
                LessonRequest(level: level, learnerLevel: learnerLevel, language: language)
            ))
        } catch {
            teacher = .failed
        }
    }
}
