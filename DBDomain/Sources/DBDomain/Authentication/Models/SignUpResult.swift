import Foundation

public enum SignUpResult: Sendable {
    case confirmationRequired(userID: UUID)
    case authenticated(AuthSession)
}
