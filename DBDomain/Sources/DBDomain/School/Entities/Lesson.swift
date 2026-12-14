//
//  Lesson.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One visit to a level: its explanation and the exercise built for it.
public struct Lesson: Hashable, Sendable {
    public let level: CourseLevel
    public let explanation: LessonExplanation
    public let exercise: Exercise

    public init(level: CourseLevel, explanation: LessonExplanation, exercise: Exercise) {
        self.level = level
        self.explanation = explanation
        self.exercise = exercise
    }
}
