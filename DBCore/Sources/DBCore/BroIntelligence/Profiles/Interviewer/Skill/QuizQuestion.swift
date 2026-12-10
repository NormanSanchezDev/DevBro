//
//  QuizQuestion.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

@Generable
struct QuizQuestion {

    @Guide(description: "Clear technical question")
    var question: String

    @Guide(description: "Four possible answers")
    var answers: [String]

    @Guide(description: "Index of the correct answer")
    var correctAnswer: Int

    @Guide(description: "Explanation of the correct answer")
    var explanation: String
}
