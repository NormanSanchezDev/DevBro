//
//  SupabaseClientProvider.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation
import Supabase

public enum SupabaseClientProvider {
    public static func makeClient(configuration: SupabaseConfiguration) -> SupabaseClient {
        SupabaseClient(
            supabaseURL: configuration.projectURL,
            supabaseKey: configuration.publishableKey,
            options: .init(auth: .init(flowType: .pkce, emitLocalSessionAsInitialSession: true))
        )
    }
}
