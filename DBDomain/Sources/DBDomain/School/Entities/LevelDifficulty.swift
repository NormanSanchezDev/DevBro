//
//  LevelDifficulty.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// How demanding a level is.
public enum LevelDifficulty: String, Codable, Hashable, Sendable, CaseIterable {
    case easy
    case medium
    case hard
}
