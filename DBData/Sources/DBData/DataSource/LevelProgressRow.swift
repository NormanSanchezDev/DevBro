//
//  LevelProgressRow.swift
//  DBData
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Foundation

/// One row of the `level_progress` table.
public struct LevelProgressRow: Codable, Sendable {
    let userID: UUID
    let courseID: String
    let levelID: String
    let completedAt: Date

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case courseID = "course_id"
        case levelID = "level_id"
        case completedAt = "completed_at"
    }

    init(progress: LevelProgress) {
        userID = progress.userID
        courseID = progress.courseID.rawValue
        levelID = progress.levelID
        completedAt = progress.completedAt
    }

    /// `nil` when the row belongs to a course this version does not know.
    var progress: LevelProgress? {
        CourseID(rawValue: courseID).map {
            LevelProgress(
                userID: userID, courseID: $0, levelID: levelID, completedAt: completedAt, syncStatus: .synced
            )
        }
    }
}
