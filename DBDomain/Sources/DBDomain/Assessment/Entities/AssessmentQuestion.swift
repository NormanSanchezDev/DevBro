//
//  AssessmentQuestion.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// A reviewed, language independent question with one or several correct options.
public struct AssessmentQuestion: Codable, Sendable, Equatable, Identifiable {
    public static let optionCount = 4

    public let id: String
    public let area: KnowledgeArea
    public let difficulty: QuestionDifficulty
    public let topic: String
    public let statement: String
    public let context: String
    public let code: String?
    public let options: [AssessmentOption]
    public let correctOptionIDs: Set<String>
    public let explanation: String

    public init(
        id: String,
        area: KnowledgeArea,
        difficulty: QuestionDifficulty,
        topic: String,
        statement: String,
        context: String,
        code: String? = nil,
        options: [AssessmentOption],
        correctOptionIDs: Set<String>,
        explanation: String
    ) {
        self.id = id
        self.area = area
        self.difficulty = difficulty
        self.topic = topic
        self.statement = statement
        self.context = context
        self.code = code
        self.options = options
        self.correctOptionIDs = correctOptionIDs
        self.explanation = explanation
    }

    /// Whether more than one option has to be selected to answer correctly.
    public var allowsMultipleSelection: Bool { correctOptionIDs.count > 1 }

    /// Whether the question can be presented and scored: filled texts, four distinct
    /// options and at least one, but not all, of them marked as correct.
    public var isValid: Bool {
        [id, topic, statement, context, explanation].allSatisfy { !normalized($0).isEmpty } &&
        options.count == Self.optionCount &&
        options.allSatisfy { !normalized($0.id).isEmpty && !normalized($0.text).isEmpty } &&
        Set(options.map(\.id)).count == Self.optionCount &&
        Set(options.map { normalized($0.text) }).count == Self.optionCount &&
        (1..<Self.optionCount).contains(correctOptionIDs.count) &&
        correctOptionIDs.isSubset(of: options.map(\.id))
    }

    private func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
