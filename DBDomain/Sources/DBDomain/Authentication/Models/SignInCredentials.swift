///
/// SignInCredentials.swift

import Foundation
import DBShared

public struct SignInCredentials: Sendable {
    public let email: String
    public let password: String

    public init(email: String, password: String) throws {
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, parts.allSatisfy({ !$0.isEmpty }),
              !email.contains(where: \.isWhitespace), !password.isEmpty else {
            throw AuthenticationError.invalidInput
        }
        self.email = email
        self.password = password
    }
}
