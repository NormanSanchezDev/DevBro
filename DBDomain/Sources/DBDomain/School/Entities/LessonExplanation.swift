//
//  LessonExplanation.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// How a level is explained in one visit.
public struct LessonExplanation: Hashable, Sendable {
    /// Who wrote the explanation.
    public enum Source: Hashable, Sendable {
        /// The on-device Teacher.
        case teacher
        /// The key ideas of the curriculum, used when the model cannot answer.
        case curriculum
    }

    public let sentences: [String]
    public let analogy: String?
    public let example: String?
    public let illustrations: [LessonIllustration]
    /// The story that introduces the exercise.
    public let mission: String?
    public let source: Source

    public init(
        sentences: [String],
        analogy: String? = nil,
        example: String? = nil,
        illustrations: [LessonIllustration] = [],
        mission: String? = nil,
        source: Source
    ) {
        self.sentences = sentences
        self.analogy = analogy
        self.example = example
        self.illustrations = illustrations
        self.mission = mission
        self.source = source
    }
}
