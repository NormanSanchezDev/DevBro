//
//  LevelProgressRemoteRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Foundation

public struct LevelProgressRemoteRepositoryImpl: LevelProgressRemoteRepository {
    private let source: any LevelProgressRemoteDataSource

    public init(source: any LevelProgressRemoteDataSource) { self.source = source }

    public func submit(_ progress: LevelProgress) async throws {
        try await source.insert(LevelProgressRow(progress: progress))
    }

    public func all(for userID: UUID) async throws -> [LevelProgress] {
        try await source.rows(userID: userID).compactMap(\.progress)
    }
}
