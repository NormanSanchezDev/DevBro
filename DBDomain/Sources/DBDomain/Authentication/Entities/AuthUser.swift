//
//  AuthUser.swift
//  DBDomain
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public struct AuthUser: Sendable, Equatable, Identifiable {
    public let id: UUID
    public let email: String?
    public let displayName: String?
    public let avatarURL: URL?
    public let isEmailVerified: Bool

    public init(
        id: UUID,
        email: String?,
        displayName: String?,
        avatarURL: URL?,
        isEmailVerified: Bool
    ) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.avatarURL = avatarURL
        self.isEmailVerified = isEmailVerified
    }
}
