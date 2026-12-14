//
//  BroIntelligenceTutorRepository.swift
//  DBData
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBCore
import DBDomain
import Foundation

/// Asks Teacher, the on-device model, to explain a level. The exercise and its answers are
/// never sent, so the model cannot reveal or judge them.
public struct BroIntelligenceTutorRepository: LessonTutorRepository {
    enum TutorError: Error {
        case emptyLesson
    }

    private let teach: @Sendable (LessonBrief) async throws -> TeacherLesson

    public init(core: BroIntelligenceCore) {
        self.init { try await core.teach($0) }
    }

    init(teach: @escaping @Sendable (LessonBrief) async throws -> TeacherLesson) {
        self.teach = teach
    }

    public func explain(_ request: LessonRequest) async throws -> LessonExplanation {
        let lesson = try await teach(Self.brief(for: request))
        let sentences = lesson.explanation.compactMap(Self.text)
        guard !sentences.isEmpty else { throw TutorError.emptyLesson }
        return LessonExplanation(
            sentences: sentences,
            analogy: Self.text(lesson.analogy),
            example: Self.text(lesson.example),
            illustrations: lesson.scene.compactMap { element in
                guard let symbol = LessonSymbol(rawValue: element.symbol.rawValue),
                      let caption = Self.text(element.caption) else { return nil }
                return LessonIllustration(symbol: symbol, caption: caption)
            },
            mission: Self.text(lesson.mission),
            source: .teacher
        )
    }

    static func brief(for request: LessonRequest) -> LessonBrief {
        let learner = switch request.learnerLevel {
        case nil, .beginner: "a child or a person who is new to programming"
        case .junior: "someone who knows the basics, so the example may show a tiny real case"
        case .midLevel, .senior: "an experienced developer who wants it simple, with an example from real software"
        }
        return LessonBrief(
            title: request.level.title,
            topic: request.level.topic,
            objectives: request.level.objectives,
            facts: request.level.keyIdeas,
            learner: learner,
            language: request.language.hasPrefix("es") ? "Spanish" : "English"
        )
    }

    private static func text(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
