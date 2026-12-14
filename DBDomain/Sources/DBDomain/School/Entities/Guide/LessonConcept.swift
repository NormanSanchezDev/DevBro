//
//  LessonConcept.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One piece of a concept and what it does.
public struct LessonConcept: Hashable, Sendable, Decodable, Identifiable {
    public let term: String
    public let text: String

    public var id: String { term }

    public init(term: String, text: String) {
        self.term = term
        self.text = text
    }
}
