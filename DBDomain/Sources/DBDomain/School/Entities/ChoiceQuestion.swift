//
//  ChoiceQuestion.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A short question with one correct option.
public struct ChoiceQuestion: Hashable, Sendable, Identifiable {
    public let id: String
    public let prompt: String
    public let options: [ExercisePiece]
    public let correctOptionID: String

    public init(id: String, prompt: String, options: [ExercisePiece], correctOptionID: String) {
        self.id = id
        self.prompt = prompt
        self.options = options
        self.correctOptionID = correctOptionID
    }
}
