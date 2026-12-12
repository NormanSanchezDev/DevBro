//
//  AssessmentQuestion.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// A reviewed, language independent, single selection question.
public struct AssessmentQuestion: Codable, Sendable, Equatable, Identifiable {
    public static let optionCount = 4

    public let id: String
    public let area: KnowledgeArea
    public let difficulty: QuestionDifficulty
    public let topic: String
    public let statement: String
    public let context: String?
    public let pseudocode: String?
    public let options: [AssessmentOption]
    public let correctOptionID: String
    public let explanation: String

    public init(
        id: String,
        area: KnowledgeArea,
        difficulty: QuestionDifficulty,
        topic: String,
        statement: String,
        context: String? = nil,
        pseudocode: String? = nil,
        options: [AssessmentOption],
        correctOptionID: String,
        explanation: String
    ) {
        self.id = id
        self.area = area
        self.difficulty = difficulty
        self.topic = topic
        self.statement = statement
        self.context = context
        self.pseudocode = pseudocode
        self.options = options
        self.correctOptionID = correctOptionID
        self.explanation = explanation
    }

    /// Whether the question can be presented and scored: filled texts, four distinct
    /// options and exactly one of them marked as correct.
    public var isValid: Bool {
        [id, topic, statement, explanation].allSatisfy { !normalized($0).isEmpty } &&
        options.count == Self.optionCount &&
        options.allSatisfy { !normalized($0.id).isEmpty && !normalized($0.text).isEmpty } &&
        Set(options.map(\.id)).count == Self.optionCount &&
        Set(options.map { normalized($0.text) }).count == Self.optionCount &&
        options.filter { $0.id == correctOptionID }.count == 1
    }

    private func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
