//
//  AssessmentRemoteDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Access to the `developer_assessments` table.
public protocol AssessmentRemoteDataSource: Sendable {
    /// Inserts the row, leaving an existing one with the same identifier untouched.
    func insert(_ row: AssessmentRow) async throws
    func row(id: UUID) async throws -> AssessmentRow?
    func latest(userID: UUID) async throws -> AssessmentRow?
}
