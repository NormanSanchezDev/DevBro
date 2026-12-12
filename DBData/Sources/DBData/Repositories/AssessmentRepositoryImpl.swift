//
//  AssessmentRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Foundation

/// Local repository that never drops a completed assessment: damaged content is copied
/// aside and every readable record is kept.
public actor AssessmentRepositoryImpl: AssessmentRepository {
    private struct Snapshot: Encodable {
        let version: Int
        let records: [AssessmentRecord]
    }

    private struct StoredSnapshot: Decodable {
        let version: Int
        let records: [Lossy]
    }

    private struct Lossy: Decodable {
        let record: AssessmentRecord?

        init(from decoder: any Decoder) throws {
            record = try? AssessmentRecord(from: decoder)
        }
    }

    private let source: any AssessmentLocalDataSource

    public init(source: any AssessmentLocalDataSource) { self.source = source }

    public func records() throws -> [AssessmentRecord] {
        guard let data = try source.read() else { return [] }
        let stored = try? JSONDecoder().decode(StoredSnapshot.self, from: data)
        let records = stored?.records.compactMap(\.record) ?? []
        if stored?.version != 1 || records.count != stored?.records.count {
            try source.quarantine()
            try write(records)
        }
        return records
    }

    public func upsert(_ record: AssessmentRecord) throws {
        var records = try self.records()
        if let index = records.firstIndex(where: { $0.id == record.id }) {
            records[index] = record
        } else {
            records.append(record)
        }
        try write(records)
    }

    private func write(_ records: [AssessmentRecord]) throws {
        try source.write(JSONEncoder().encode(Snapshot(version: 1, records: records)))
    }
}
