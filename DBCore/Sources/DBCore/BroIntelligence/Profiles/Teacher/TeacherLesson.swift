//
//  TeacherLesson.swift
//  DBCore
//
//  Created by Norman Sánchez on 14/12/26.
//

import FoundationModels

/// The explanation Teacher writes for one visit to a lesson.
///
/// It holds no answers: whoever presents the exercise corrects it.
///
/// ## Example
///
/// ```swift
/// let lesson = TeacherLesson(
///     explanation: ["An algorithm is a list of steps."],
///     analogy: "It is like a recipe.",
///     example: "To brush your teeth you follow steps.",
///     scene: [.init(symbol: .recipe, caption: "Steps in order")],
///     mission: "Help the robot make breakfast."
/// )
/// ```
@Generable
public struct TeacherLesson: Sendable {
    /// The idea of the lesson in short sentences.
    @Guide(description: "The idea in very short sentences a child understands.", .count(2...4))
    public let explanation: [String]
    /// A comparison with daily life.
    @Guide(description: "One comparison with daily life, in one or two short sentences.")
    public let analogy: String
    /// A tiny concrete example.
    @Guide(description: "One tiny concrete example, in one or two short sentences.")
    public let example: String
    /// The drawings that tell the example.
    @Guide(description: "Drawings that tell the example in order.", .count(3))
    public let scene: [TeacherSceneElement]
    /// The story that introduces the exercise.
    @Guide(description: "One cheerful sentence inviting to practice. Never include answers.")
    public let mission: String

    /// Creates an explanation.
    ///
    /// - Parameters:
    ///   - explanation: The idea of the lesson in short sentences.
    ///   - analogy: A comparison with daily life.
    ///   - example: A tiny concrete example.
    ///   - scene: The drawings that tell the example.
    ///   - mission: The story that introduces the exercise.
    public init(
        explanation: [String],
        analogy: String,
        example: String,
        scene: [TeacherSceneElement],
        mission: String
    ) {
        self.explanation = explanation
        self.analogy = analogy
        self.example = example
        self.scene = scene
        self.mission = mission
    }
}
