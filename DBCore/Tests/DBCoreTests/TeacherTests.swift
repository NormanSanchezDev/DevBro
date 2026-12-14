//
//  TeacherTests.swift
//  DBCoreTests
//
//  Created by Norman Sánchez on 14/12/26.
//

@testable import DBCore
import FoundationModels
import Testing

struct TeacherTests {
    private let brief = LessonBrief(
        title: "Algorithms", topic: "Steps", objectives: ["Order steps"],
        facts: ["An algorithm is a list of steps."], learner: "new to programming", language: "Spanish"
    )

    @Test func promptCarriesOnlyTheVerifiedMaterial() {
        for part in ["Spanish", "Algorithms", "Steps", "- Order steps", "- An algorithm is a list of steps.",
                     "new to programming"] {
            #expect(brief.prompt.contains(part))
        }
    }

    @Test func profileIsBuildable() {
        _ = TeacherProfile().body
    }

    @Test func generatedLessonRoundTripsThroughTheModelFormat() throws {
        let lesson = TeacherLesson(
            explanation: ["One", "Two"], analogy: "Like a recipe", example: "Breakfast",
            scene: [.init(symbol: .recipe, caption: "Steps")], mission: "Play"
        )
        let decoded = try TeacherLesson(lesson.generatedContent)
        #expect(decoded.explanation == ["One", "Two"])
        #expect(decoded.scene.map(\.symbol) == [.recipe])
        #expect(decoded.mission == "Play")
    }
}
