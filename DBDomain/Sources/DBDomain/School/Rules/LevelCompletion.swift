//
//  LevelCompletion.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation

extension LevelProgressRepository {
    /// Stores a passed level. Repeating a completed level keeps its first completion.
    func recordCompletion(of level: CourseLevel, userID: UUID, at date: Date) async throws {
        let completed = try await records()
            .contains { $0.userID == userID && $0.levelID == level.id }
        if !completed {
            try await upsert(LevelProgress(
                userID: userID,
                courseID: level.courseID,
                levelID: level.id,
                completedAt: date
            ))
        }
    }
}
