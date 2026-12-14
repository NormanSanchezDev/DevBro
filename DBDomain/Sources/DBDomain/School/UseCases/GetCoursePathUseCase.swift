//
//  GetCoursePathUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation

/// Reads a course as the path of one account.
public struct GetCoursePathUseCase: Sendable {
    private let curriculum: any CurriculumRepository
    private let progress: any LevelProgressRepository

    public init(curriculum: any CurriculumRepository, progress: any LevelProgressRepository) {
        self.curriculum = curriculum
        self.progress = progress
    }

    public func execute(_ courseID: CourseID, for userID: UUID, language: String) async throws -> [PathStep] {
        let course = try await curriculum.course(courseID, language: language)
        let completed = try await progress.records()
            .filter { $0.userID == userID && $0.courseID == courseID }
            .map(\.levelID)
        return LearningPathRules.steps(of: course, completed: Set(completed))
    }
}
