//
//  AssessmentRemoteRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Account storage of completed assessments.
public protocol AssessmentRemoteRepository: Sendable {
    /// Stores the record once, however many times it is submitted, and returns only after
    /// confirming that the account holds it.
    func submit(_ record: AssessmentRecord, for userID: UUID) async throws
    func latest(for userID: UUID) async throws -> AssessmentRecord?
}
