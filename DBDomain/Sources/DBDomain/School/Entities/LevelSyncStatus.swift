//
//  LevelSyncStatus.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Whether a completed level already reached the account.
public enum LevelSyncStatus: String, Codable, Hashable, Sendable {
    case pending
    case synced
}
