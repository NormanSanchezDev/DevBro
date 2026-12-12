//
//  AssessmentRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Local storage of completed assessments. It never removes a record.
public protocol AssessmentRepository: Sendable {
    func records() async throws -> [AssessmentRecord]
    func upsert(_ record: AssessmentRecord) async throws
}
