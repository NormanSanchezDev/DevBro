//
//  SupabaseLevelProgressDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 14/12/26.
//

import Foundation
import Supabase

/// Supabase implementation of ``LevelProgressRemoteDataSource``. Row level security limits
/// every call to the signed in account.
public struct SupabaseLevelProgressDataSource: LevelProgressRemoteDataSource {
    private static let table = "level_progress"

    private let client: SupabaseClient

    public init(client: SupabaseClient) { self.client = client }

    public func insert(_ row: LevelProgressRow) async throws {
        try await client.from(Self.table)
            .upsert(row, onConflict: "user_id,level_id", returning: .minimal, ignoreDuplicates: true)
            .execute()
    }

    public func rows(userID: UUID) async throws -> [LevelProgressRow] {
        try await client.from(Self.table)
            .select()
            .eq("user_id", value: userID)
            .execute()
            .value
    }
}
