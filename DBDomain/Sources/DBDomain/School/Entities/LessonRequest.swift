//
//  LessonRequest.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// What an explanation has to be written for.
public struct LessonRequest: Hashable, Sendable {
    public let level: CourseLevel
    /// The person's assessed level, when they have one.
    public let learnerLevel: DeveloperKnowledgeLevel?
    public let language: String

    public init(level: CourseLevel, learnerLevel: DeveloperKnowledgeLevel?, language: String) {
        self.level = level
        self.learnerLevel = learnerLevel
        self.language = language
    }
}
