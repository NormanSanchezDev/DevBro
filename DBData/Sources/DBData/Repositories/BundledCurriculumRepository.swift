//
//  BundledCurriculumRepository.swift
//  DBData
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Foundation

/// Reads the reviewed curriculum shipped with the app, one file per course. A course with a
/// damaged level is rejected as a whole, so the path never skips a step.
public struct BundledCurriculumRepository: CurriculumRepository {
    private struct Entry: Decodable {
        let id: String
        let difficulty: LevelDifficulty
        let en: Localized
        let es: Localized
        let exercise: Blueprint?
    }

    private struct Localized: Decodable {
        let title: String
        let topic: String
        let objectives: [String]
        let ideas: [String]
    }

    private struct Blueprint: Decodable {
        enum Kind: String, Decodable {
            case order, classify, choice
        }

        let kind: Kind
        let sample: Int
        let steps: [Text]?
        let categories: [Text]?
        let items: [Text]?
        let questions: [Question]?
    }

    private struct Text: Decodable {
        let id: String
        let category: String?
        let en: String
        let es: String
    }

    private struct Question: Decodable {
        let id: String
        let correct: Int
        let en: Wording
        let es: Wording
    }

    private struct Wording: Decodable {
        let prompt: String
        let options: [String]
    }

    private struct Guides: Decodable {
        let en: LessonGuide
        let es: LessonGuide
    }

    private let file: @Sendable (CourseID) -> Data?
    private let guide: @Sendable (String) -> Data?

    public init() {
        self.init(
            file: { Self.resource($0.rawValue, in: "Curriculum") },
            guide: { Self.resource($0, in: "Curriculum/Guides") }
        )
    }

    init(
        file: @escaping @Sendable (CourseID) -> Data?,
        guide: @escaping @Sendable (String) -> Data? = { _ in nil }
    ) {
        self.file = file
        self.guide = guide
    }

    private static func resource(_ name: String, in directory: String) -> Data? {
        Bundle.module
            .url(forResource: name, withExtension: "json", subdirectory: directory)
            .flatMap { try? Data(contentsOf: $0) }
    }

    /// A level with a guide file must have a consistent guide in both languages.
    private func lessonGuide(of level: String, spanish: Bool) throws -> LessonGuide? {
        guard let data = guide(level) else { return nil }
        guard let guides = try? JSONDecoder().decode(Guides.self, from: data),
              guides.en.isConsistent, guides.es.isConsistent else { throw SchoolError.curriculumUnavailable }
        return spanish ? guides.es : guides.en
    }

    public func course(_ id: CourseID, language: String) async throws -> Course {
        guard let data = file(id),
              let entries = try? JSONDecoder().decode([Entry].self, from: data),
              !entries.isEmpty else { throw SchoolError.curriculumUnavailable }
        let spanish = language.hasPrefix("es")
        return Course(id: id, levels: try entries.enumerated().map { index, entry in
            let text = spanish ? entry.es : entry.en
            let guide = try lessonGuide(of: entry.id, spanish: spanish)
            let exercise = try entry.exercise.map { try blueprint($0, spanish: spanish) }
            guard guide != nil || exercise != nil else { throw SchoolError.curriculumUnavailable }
            return CourseLevel(
                id: entry.id,
                courseID: id,
                order: index + 1,
                difficulty: entry.difficulty,
                title: text.title,
                topic: text.topic,
                objectives: text.objectives,
                keyIdeas: text.ideas,
                blueprint: exercise,
                guide: guide
            )
        })
    }

    private func blueprint(_ source: Blueprint, spanish: Bool) throws -> ExerciseBlueprint {
        func pieces(_ texts: [Text]) -> [ExercisePiece] {
            texts.map { ExercisePiece(id: $0.id, text: spanish ? $0.es : $0.en) }
        }
        switch source.kind {
        case .order:
            guard let steps = source.steps, steps.count >= source.sample, source.sample > 1 else { break }
            return .order(steps: pieces(steps), sample: source.sample)
        case .classify:
            guard let categories = source.categories, let items = source.items,
                  items.count >= source.sample, source.sample >= categories.count else { break }
            let identifiers = Set(categories.map(\.id))
            let classified = items.compactMap { item -> ClassifiableItem? in
                guard let category = item.category, identifiers.contains(category) else { return nil }
                return ClassifiableItem(id: item.id, text: spanish ? item.es : item.en, categoryID: category)
            }
            guard classified.count == items.count,
                  identifiers == Set(classified.map(\.categoryID)) else { break }
            return .classify(categories: pieces(categories), items: classified, sample: source.sample)
        case .choice:
            guard let questions = source.questions, questions.count >= source.sample, source.sample > 0,
                  questions.allSatisfy({
                      $0.en.options.indices.contains($0.correct) && $0.es.options.count == $0.en.options.count
                  }) else { break }
            return .choice(questions: questions.map { question in
                let wording = spanish ? question.es : question.en
                return ChoiceQuestion(
                    id: question.id,
                    prompt: wording.prompt,
                    options: wording.options.enumerated().map { ExercisePiece(id: String($0), text: $1) },
                    correctOptionID: String(question.correct)
                )
            }, sample: source.sample)
        }
        throw SchoolError.curriculumUnavailable
    }
}
