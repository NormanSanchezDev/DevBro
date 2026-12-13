//
//  Achievement.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// A milestone of the person's practice. It is derived from what is stored, never saved apart.
public struct Achievement: Sendable, Equatable, Identifiable {
    public enum Kind: String, Sendable, CaseIterable {
        case firstDiagnostic
        case firstQuiz
        case perfectQuiz
        case fiveAreas
        case allAreas
        case threeDayStreak
        case firstConversation
        case tenConversations
    }

    public let kind: Kind
    public let unlockedAt: Date?

    public init(kind: Kind, unlockedAt: Date?) {
        self.kind = kind
        self.unlockedAt = unlockedAt
    }

    public var id: Kind { kind }
    public var isUnlocked: Bool { unlockedAt != nil }
}
