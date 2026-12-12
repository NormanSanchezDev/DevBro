import Foundation

public struct AuthSession: Sendable, Equatable {
    public let user: AuthUser
    public let expiresAt: Date

    public init(user: AuthUser, expiresAt: Date) {
        self.user = user
        self.expiresAt = expiresAt
    }

    public var isValid: Bool { expiresAt > .now }
}
