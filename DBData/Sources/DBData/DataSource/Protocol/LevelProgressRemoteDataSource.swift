//
//  LevelProgressRemoteDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation

public protocol LevelProgressRemoteDataSource: Sendable {
    /// Adds the row, keeping the one already stored for the same account and level.
    func insert(_ row: LevelProgressRow) async throws
    func rows(userID: UUID) async throws -> [LevelProgressRow]
}
