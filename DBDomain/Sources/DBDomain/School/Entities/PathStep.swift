//
//  PathStep.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A level of the path together with its state.
public struct PathStep: Hashable, Sendable, Identifiable {
    public let level: CourseLevel
    public let state: LevelState

    public var id: String { level.id }

    public init(level: CourseLevel, state: LevelState) {
        self.level = level
        self.state = state
    }
}
