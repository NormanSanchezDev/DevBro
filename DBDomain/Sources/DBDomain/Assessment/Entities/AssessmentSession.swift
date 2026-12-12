//
//  AssessmentSession.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// An assessment in progress. The next question is derived from the answers and the seed,
/// so this value is all that is needed to resume after the app is closed.
public struct AssessmentSession: Codable, Sendable, Equatable, Identifiable {
    public let id: UUID
    public let bankVersion: String
    public let seed: UInt64
    public var answers: [AssessmentAnswer]

    public init(id: UUID = UUID(), bankVersion: String, seed: UInt64, answers: [AssessmentAnswer] = []) {
        self.id = id
        self.bankVersion = bankVersion
        self.seed = seed
        self.answers = answers
    }

    public var isFinished: Bool { AdaptiveAssessment.isFinished(answers) }
}
