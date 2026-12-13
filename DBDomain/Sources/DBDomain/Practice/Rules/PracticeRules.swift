//
//  PracticeRules.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// The fixed numbers of practice quizzes.
public enum PracticeRules {
    public static let questionsPerQuiz = 5
    public static let passingScore = 80

    /// The difficulty that a person of a level practices first.
    static func difficulty(for level: DeveloperKnowledgeLevel?) -> QuestionDifficulty {
        switch level {
        case .beginner, nil: .introductory
        case .junior, .midLevel: .intermediate
        case .senior: .advanced
        }
    }
}
