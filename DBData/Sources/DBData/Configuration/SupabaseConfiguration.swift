//
//  SupabaseConfiguration.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public struct SupabaseConfiguration: Sendable {
    public let projectURL: URL
    public let publishableKey: String
    public let confirmationURL: URL
    public let oauthURL: URL

    public init(projectURL: URL, publishableKey: String, confirmationURL: URL, oauthURL: URL) {
        self.projectURL = projectURL
        self.publishableKey = publishableKey
        self.confirmationURL = confirmationURL
        self.oauthURL = oauthURL
    }
}
