//
//  LevelProgress.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation

/// A level completed by an account.
public struct LevelProgress: Codable, Hashable, Sendable {
    public let userID: UUID
    public let courseID: CourseID
    public let levelID: String
    public let completedAt: Date
    public var syncStatus: LevelSyncStatus

    public init(
        userID: UUID,
        courseID: CourseID,
        levelID: String,
        completedAt: Date,
        syncStatus: LevelSyncStatus = .pending
    ) {
        self.userID = userID
        self.courseID = courseID
        self.levelID = levelID
        self.completedAt = completedAt
        self.syncStatus = syncStatus
    }
}
