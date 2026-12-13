//
//  PracticeUseCases.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain

public struct PracticeUseCases: Sendable {
    let list: ListQuizzesUseCase
    let start: StartQuizUseCase
    let submit: SubmitQuizUseCase
    let achievements: GetAchievementsUseCase

    /// Wires every practice use case from its repositories.
    public init(
        bank: any QuestionBankRepository,
        quizzes: any QuizRepository,
        assessments: any AssessmentRepository,
        conversations: any ConversationRepository
    ) {
        list = .init(repository: quizzes)
        start = .init(bank: bank, repository: quizzes)
        submit = .init(repository: quizzes)
        achievements = .init(quizzes: quizzes, assessments: assessments, conversations: conversations)
    }
}
