//
//  LevelState.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Where a level stands in the path of one person.
public enum LevelState: Hashable, Sendable {
    case completed
    case current
    case locked
}
