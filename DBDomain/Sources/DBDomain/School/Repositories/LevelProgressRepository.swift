//
//  LevelProgressRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Local storage of completed levels.
public protocol LevelProgressRepository: Sendable {
    func records() async throws -> [LevelProgress]
    /// Replaces the record of the same account and level, or adds it.
    func upsert(_ progress: LevelProgress) async throws
}
