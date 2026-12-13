//
//  AchievementRules.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Decides which achievements the stored facts unlock, and when each one happened.
enum AchievementRules {
    private static let areasForExplorer = 5
    private static let streakLength = 3
    private static let conversationsForCurious = 10

    static func evaluate(
        diagnosticDate: Date?,
        attempts: [QuizAttempt],
        conversationDates: [Date],
        calendar: Calendar
    ) -> [Achievement] {
        let attempts = attempts.sorted { $0.completedAt < $1.completedAt }
        let conversations = conversationDates.sorted()
        return Achievement.Kind.allCases.map { kind in
            let date: Date? = switch kind {
            case .firstDiagnostic: diagnosticDate
            case .firstQuiz: attempts.first?.completedAt
            case .perfectQuiz: attempts.first { $0.score == 100 }?.completedAt
            case .fiveAreas: dateReaching(areasForExplorer, areasOf: attempts)
            case .allAreas: dateReaching(KnowledgeArea.allCases.count, areasOf: attempts.filter(\.isPassed))
            case .threeDayStreak: streakDate(attempts, calendar: calendar)
            case .firstConversation: conversations.first
            case .tenConversations:
                conversations.count >= conversationsForCurious ? conversations[conversationsForCurious - 1] : nil
            }
            return Achievement(kind: kind, unlockedAt: date)
        }
    }

    private static func dateReaching(_ count: Int, areasOf attempts: [QuizAttempt]) -> Date? {
        var areas = Set<KnowledgeArea>()
        return attempts.first { attempt in
            areas.insert(attempt.area)
            return areas.count >= count
        }?.completedAt
    }

    private static func streakDate(_ attempts: [QuizAttempt], calendar: Calendar) -> Date? {
        var length = 0
        var previous: Date?
        for attempt in attempts {
            let day = calendar.startOfDay(for: attempt.completedAt)
            if day == previous { continue }
            let continues = previous.flatMap { calendar.date(byAdding: .day, value: 1, to: $0) } == day
            length = continues ? length + 1 : 1
            previous = day
            if length >= streakLength { return attempt.completedAt }
        }
        return nil
    }
}
