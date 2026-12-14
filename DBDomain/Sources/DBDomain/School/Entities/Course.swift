//
//  Course.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A course with its levels in the order they are learned.
public struct Course: Hashable, Sendable, Identifiable {
    public let id: CourseID
    public let levels: [CourseLevel]

    public init(id: CourseID, levels: [CourseLevel]) {
        self.id = id
        self.levels = levels.sorted { $0.order < $1.order }
    }
}
