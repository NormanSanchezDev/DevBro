//
//  BankQuestionRepository.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Foundation

/// Reads the reviewed question bank shipped with the app, one file per knowledge area.
/// Entries that cannot be decoded, are invalid or repeat another one are left out.
public struct BankQuestionRepository: QuestionBankRepository {
    static let version = "1.0"

    private struct Entry: Decodable {
        let id: String
        let difficulty: QuestionDifficulty
        let topic: String
        let correct: String
        let code: String?
        let en: Localized
        let es: Localized
    }

    private struct Localized: Decodable {
        let statement: String
        let context: String?
        let options: [String]
        let explanation: String
    }

    private struct Lossy: Decodable {
        let entry: Entry?

        init(from decoder: any Decoder) throws {
            entry = try? Entry(from: decoder)
        }
    }

    private let file: @Sendable (KnowledgeArea) -> Data?

    public init() {
        self.init { area in
            Bundle.module
                .url(forResource: area.rawValue, withExtension: "json", subdirectory: "AssessmentBank")
                .flatMap { try? Data(contentsOf: $0) }
        }
    }

    init(file: @escaping @Sendable (KnowledgeArea) -> Data?) {
        self.file = file
    }

    public func bank(language: String) async throws -> QuestionBank {
        var identifiers = Set<String>()
        var statements = Set<String>()
        let questions = KnowledgeArea.allCases.flatMap { area in
            entries(of: area)
                .map { question($0, area: area, spanish: language.hasPrefix("es")) }
                .filter {
                    $0.isValid && identifiers.insert($0.id).inserted &&
                    statements.insert($0.statement + ($0.pseudocode ?? "")).inserted
                }
        }
        guard !questions.isEmpty else { throw AssessmentError.bankUnavailable }
        return QuestionBank(version: Self.version, questions: questions)
    }

    private func entries(of area: KnowledgeArea) -> [Entry] {
        guard let data = file(area),
              let entries = try? JSONDecoder().decode([Lossy].self, from: data) else { return [] }
        return entries.compactMap(\.entry)
    }

    private func question(_ entry: Entry, area: KnowledgeArea, spanish: Bool) -> AssessmentQuestion {
        let text = spanish ? entry.es : entry.en
        let letters = ["a", "b", "c", "d"]
        return AssessmentQuestion(
            id: entry.id,
            area: area,
            difficulty: entry.difficulty,
            topic: entry.topic,
            statement: text.statement,
            context: text.context,
            pseudocode: entry.code,
            options: zip(letters, text.options).map { AssessmentOption(id: $0, text: $1) },
            correctOptionID: entry.correct,
            explanation: text.explanation
        )
    }
}
