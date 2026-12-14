//
//  GlobalConstants.swift
//  DevBro
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

/// A enum to concentrate constants configuration, to avoid hardcode strings on the code and provies visibility
/// to developer.
public enum GlobalConstants {
    static let environmentVariableUITestRun: String = "DEVBRO_UI_TEST_RUN"
    static let progressFilePath: String = "DevBro/onboarding.json"
    static let assessmentsFilePath: String = "DevBro/assessments.json"
    static let quizzesFilePath: String = "DevBro/quizzes.json"
    static let chatStorePath: String = "DevBro/chat.store"
    static let schoolProgressFilePath: String = "DevBro/school-progress.json"
    static let httpProtocol: String = "http"
    static let secureHttpProtocol: String = "https"
    static let devProviders: String = "DEVBRO_AUTH_PROVIDERS"
    static let separator: String = ","
    static let bundlePrefix: String = "$("
    static let supabaseURLKey: String = "DEVBRO_SUPABASE_URL"
    static let supabasePublishableKey: String = "DEVBRO_SUPABASE_PUBLISHABLE_KEY"
    static let publishablePrefixKey: String = "sb_publishable_"
    static let supabaseProjectURLKey: String = "DEVBRO_CONFIRMATION_URL"
    static let supabaseOAuthURLKey: String = "DEVBRO_OAUTH_URL"
    
    ///
    ///   A static function to proview temproraryPath by ID
    static func getTemporaryPath(_ id: UUID) -> String {
        "DevBro/UI-tests/\(id).json"
    }

    /// The temporary assessments file of one UI test run.
    static func getTemporaryAssessmentsPath(_ id: UUID) -> String {
        "DevBro/UI-tests/\(id)-assessments.json"
    }

    /// The temporary quizzes file of one UI test run.
    static func getTemporaryQuizzesPath(_ id: UUID) -> String {
        "DevBro/UI-tests/\(id)-quizzes.json"
    }

    /// The temporary school progress file of one UI test run.
    static func getTemporarySchoolPath(_ id: UUID) -> String {
        "DevBro/UI-tests/\(id)-school.json"
    }

    /// The temporary chat store of one UI test run.
    static func getTemporaryChatPath(_ id: UUID) -> String {
        "DevBro/UI-tests/\(id)-chat.store"
    }
}
