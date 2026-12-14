//
//  CourseLevel.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One step of a course: what has to be learned and how it is evaluated.
public struct CourseLevel: Hashable, Sendable, Identifiable {
    public let id: String
    public let courseID: CourseID
    public let order: Int
    public let difficulty: LevelDifficulty
    public let title: String
    public let topic: String
    public let objectives: [String]
    /// The verified facts an explanation must stay within.
    public let keyIdeas: [String]
    /// The verified material the exercise is built from, when the level has no guide.
    public let blueprint: ExerciseBlueprint?
    /// The sections and activities of the level, when they have been written.
    public let guide: LessonGuide?

    public init(
        id: String,
        courseID: CourseID,
        order: Int,
        difficulty: LevelDifficulty,
        title: String,
        topic: String,
        objectives: [String],
        keyIdeas: [String],
        blueprint: ExerciseBlueprint? = nil,
        guide: LessonGuide? = nil
    ) {
        self.id = id
        self.courseID = courseID
        self.order = order
        self.difficulty = difficulty
        self.title = title
        self.topic = topic
        self.objectives = objectives
        self.keyIdeas = keyIdeas
        self.blueprint = blueprint
        self.guide = guide
    }
}
