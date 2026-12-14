//
//  ExercisePiece.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A short text of an exercise: a step, a category or an option.
public struct ExercisePiece: Hashable, Sendable, Decodable, Identifiable {
    public let id: String
    public let text: String

    public init(id: String, text: String) {
        self.id = id
        self.text = text
    }
}
