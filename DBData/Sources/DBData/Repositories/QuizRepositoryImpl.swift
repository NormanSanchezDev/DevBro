//
//  QuizRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Foundation

/// Stores finished quizzes in one protected file. Damaged content is copied aside.
public actor QuizRepositoryImpl: QuizRepository {
    private let source: any AssessmentLocalDataSource

    public init(source: any AssessmentLocalDataSource) { self.source = source }

    public func attempts(ownerID: UUID) throws -> [QuizAttempt] {
        try all().filter { $0.ownerID == ownerID }
    }

    public func save(_ attempt: QuizAttempt) throws {
        try source.write(JSONEncoder().encode(all() + [attempt]))
    }

    private func all() throws -> [QuizAttempt] {
        guard let data = try source.read() else { return [] }
        do {
            return try JSONDecoder().decode([QuizAttempt].self, from: data)
        } catch {
            try source.quarantine()
            try source.write(JSONEncoder().encode([QuizAttempt]()))
            return []
        }
    }
}
