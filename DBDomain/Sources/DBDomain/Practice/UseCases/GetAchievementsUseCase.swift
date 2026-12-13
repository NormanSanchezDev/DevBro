//
//  GetAchievementsUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Derives the achievements of an account from its assessments, quizzes and conversations.
public struct GetAchievementsUseCase: Sendable {
    private let quizzes: any QuizRepository
    private let assessments: any AssessmentRepository
    private let conversations: any ConversationRepository

    public init(
        quizzes: any QuizRepository,
        assessments: any AssessmentRepository,
        conversations: any ConversationRepository
    ) {
        self.quizzes = quizzes
        self.assessments = assessments
        self.conversations = conversations
    }

    public func execute(ownerID: UUID, calendar: Calendar = .current) async throws -> [Achievement] {
        AchievementRules.evaluate(
            diagnosticDate: try await assessments.records()
                .filter { $0.ownerID == ownerID }
                .map(\.result.completedAt)
                .min(),
            attempts: try await quizzes.attempts(ownerID: ownerID),
            conversationDates: try await conversations.conversations(ownerID: ownerID).map(\.createdAt),
            calendar: calendar
        )
    }
}
