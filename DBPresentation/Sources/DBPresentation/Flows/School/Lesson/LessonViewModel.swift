//
//  LessonViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
final class LessonViewModel {
    let uiState = LessonUI()
    let level: CourseLevel
    private(set) var lesson: Lesson?
    private let user: AuthUser
    private let router: SchoolRouter
    private let school: SchoolUseCases
    private let assessments: GetAssessmentUseCase

    // MARK: - Initializer
    init(
        level: CourseLevel,
        user: AuthUser,
        router: SchoolRouter,
        school: SchoolUseCases,
        assessments: GetAssessmentUseCase
    ) {
        self.level = level
        self.user = user
        self.router = router
        self.school = school
        self.assessments = assessments
    }

    // MARK: - Actions

    /// Asks Teacher once per visit, adapted to the person's assessed level.
    func load(language: String) async {
        guard lesson == nil else { return }
        let learnerLevel = try? await assessments.latest(for: user.id)?.result.estimatedLevel
        lesson = try? await school.start.execute(
            LessonRequest(level: level, learnerLevel: learnerLevel, language: language)
        )
    }

    func practice() {
        guard let lesson else { return }
        router.push(.exercise(lesson))
    }
}
