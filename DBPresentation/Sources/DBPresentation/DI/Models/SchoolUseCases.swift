//
//  SchoolUseCases.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain

public struct SchoolUseCases: Sendable {
    let path: GetCoursePathUseCase
    let start: StartLessonUseCase
    let submit: SubmitExerciseUseCase
    let synchronize: SyncLevelProgressUseCase
    let complete: CompleteLevelUseCase
    let explain: ExplainLevelUseCase

    /// Wires every school use case from its repositories.
    public init(
        curriculum: any CurriculumRepository,
        tutor: any LessonTutorRepository,
        progress: any LevelProgressRepository,
        remote: any LevelProgressRemoteRepository
    ) {
        path = .init(curriculum: curriculum, progress: progress)
        start = .init(tutor: tutor)
        submit = .init(progress: progress)
        synchronize = .init(repository: progress, remote: remote)
        complete = .init(progress: progress)
        explain = .init(tutor: tutor)
    }
}
