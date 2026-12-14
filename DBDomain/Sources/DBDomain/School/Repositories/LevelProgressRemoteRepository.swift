//
//  LevelProgressRemoteRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation

/// Account storage of completed levels.
public protocol LevelProgressRemoteRepository: Sendable {
    /// Stores the completion once, however many times it is submitted.
    func submit(_ progress: LevelProgress) async throws
    func all(for userID: UUID) async throws -> [LevelProgress]
}
