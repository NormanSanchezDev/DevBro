//
//  AssessmentRecord.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// A completed assessment as it is stored: its result, the answers that support it and
/// its relation with an account. An `ownerID` of `nil` means no account claimed it yet.
public struct AssessmentRecord: Codable, Sendable, Equatable, Identifiable {
    public var result: AssessmentResult
    public let answers: [AssessmentAnswer]
    public var ownerID: UUID?
    public var syncStatus: AssessmentSyncStatus

    public init(
        result: AssessmentResult,
        answers: [AssessmentAnswer],
        ownerID: UUID? = nil,
        syncStatus: AssessmentSyncStatus = .pending
    ) {
        self.result = result
        self.answers = answers
        self.ownerID = ownerID
        self.syncStatus = syncStatus
    }

    public var id: UUID { result.assessmentID }
}
