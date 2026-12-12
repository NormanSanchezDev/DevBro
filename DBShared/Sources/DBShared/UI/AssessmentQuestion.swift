//
//  AssessmentQuestion.swift
//  DBShared
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public struct AssessmentQuestion: Codable, Sendable, Equatable {
    public let title: String
    public let description: String
    public let swiftCode: String?
    public let options: [String]
    public let correctIndex: Int

    public init(title: String, description: String, swiftCode: String?, options: [String], correctIndex: Int) {
        self.title = title
        self.description = description
        self.swiftCode = swiftCode
        self.options = options
        self.correctIndex = correctIndex
    }

    public var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        options.count == 4 &&
        options.indices.contains(correctIndex) &&
        options.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } &&
        Set(options.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }).count == 4
    }
}
