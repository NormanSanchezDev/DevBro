//
//  LevelProgressRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Foundation

/// Local storage of completed levels. Damaged content is copied aside before starting over.
public actor LevelProgressRepositoryImpl: LevelProgressRepository {
    private let source: any AssessmentLocalDataSource

    public init(source: any AssessmentLocalDataSource) { self.source = source }

    public func records() throws -> [LevelProgress] {
        guard let data = try source.read() else { return [] }
        if let records = try? JSONDecoder().decode([LevelProgress].self, from: data) { return records }
        try source.quarantine()
        try source.write(JSONEncoder().encode([LevelProgress]()))
        return []
    }

    public func upsert(_ progress: LevelProgress) throws {
        var records = try self.records()
        records.removeAll { $0.userID == progress.userID && $0.levelID == progress.levelID }
        records.append(progress)
        try source.write(JSONEncoder().encode(records))
    }
}
