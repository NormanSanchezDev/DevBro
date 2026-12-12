//
//  AssessmentRow.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Foundation

/// One row of the `developer_assessments` table.
public struct AssessmentRow: Codable, Sendable, Equatable {
    public struct Payload: Codable, Sendable, Equatable {
        let result: AssessmentResult
        let answers: [AssessmentAnswer]
    }

    let id: UUID
    let userID: UUID
    let version: String
    let completedAt: Date
    let level: String
    let overallScore: Int
    let payload: Payload

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case version
        case completedAt = "completed_at"
        case level
        case overallScore = "overall_score"
        case payload
    }

    init(record: AssessmentRecord, userID: UUID) {
        id = record.id
        self.userID = userID
        version = record.result.assessmentVersion
        completedAt = record.result.completedAt
        level = record.result.estimatedLevel.rawValue
        overallScore = record.result.overallScore
        payload = .init(result: record.result, answers: record.answers)
    }

    var record: AssessmentRecord {
        .init(result: payload.result, answers: payload.answers, ownerID: userID, syncStatus: .synced)
    }
}
