//
//  LessonBrief.swift
//  DBCore
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The verified material Teacher explains in one lesson.
///
/// ## Example
///
/// ```swift
/// let brief = LessonBrief(
///     title: "What is an algorithm?",
///     topic: "Algorithms",
///     objectives: ["Recognize an algorithm in daily life"],
///     facts: ["An algorithm is a list of steps in order."],
///     learner: "new to programming",
///     language: "English"
/// )
/// ```
public struct LessonBrief: Hashable, Sendable {
    /// The title of the lesson.
    public let title: String
    /// The topic the lesson belongs to.
    public let topic: String
    /// What the learner should be able to do afterwards.
    public let objectives: [String]
    /// The only facts the explanation may rely on.
    public let facts: [String]
    /// A short description of who is learning.
    public let learner: String
    /// The English name of the language to answer in.
    public let language: String

    /// Creates the material of a lesson.
    ///
    /// - Parameters:
    ///   - title: The title of the lesson.
    ///   - topic: The topic the lesson belongs to.
    ///   - objectives: What the learner should be able to do afterwards.
    ///   - facts: The only facts the explanation may rely on.
    ///   - learner: A short description of who is learning.
    ///   - language: The English name of the language to answer in.
    public init(
        title: String,
        topic: String,
        objectives: [String],
        facts: [String],
        learner: String,
        language: String
    ) {
        self.title = title
        self.topic = topic
        self.objectives = objectives
        self.facts = facts
        self.learner = learner
        self.language = language
    }

    var prompt: String {
        """
        Teach this lesson in \(language).
        Lesson: \(title)
        Topic: \(topic)
        Goals:
        \(objectives.map { "- \($0)" }.joined(separator: "\n"))
        Facts:
        \(facts.map { "- \($0)" }.joined(separator: "\n"))
        The learner is \(learner).
        """
    }
}
