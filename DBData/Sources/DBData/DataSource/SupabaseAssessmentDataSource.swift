//
//  SupabaseAssessmentDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation
import Supabase

/// Supabase implementation of ``AssessmentRemoteDataSource``. Row level security limits
/// every call to the signed in account.
public struct SupabaseAssessmentDataSource: AssessmentRemoteDataSource {
    private static let table = "developer_assessments"

    private let client: SupabaseClient

    public init(client: SupabaseClient) { self.client = client }

    public func insert(_ row: AssessmentRow) async throws {
        try await client.from(Self.table)
            .upsert(row, onConflict: "id", returning: .minimal, ignoreDuplicates: true)
            .execute()
    }

    public func row(id: UUID) async throws -> AssessmentRow? {
        let rows: [AssessmentRow] = try await client.from(Self.table)
            .select()
            .eq("id", value: id)
            .limit(1)
            .execute()
            .value
        return rows.first
    }

    public func latest(userID: UUID) async throws -> AssessmentRow? {
        let rows: [AssessmentRow] = try await client.from(Self.table)
            .select()
            .eq("user_id", value: userID)
            .order("completed_at", ascending: false)
            .limit(1)
            .execute()
            .value
        return rows.first
    }
}
