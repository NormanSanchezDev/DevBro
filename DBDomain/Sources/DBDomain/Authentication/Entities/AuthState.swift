public enum AuthState: Sendable, Equatable {
    case authenticated(AuthSession)
    case signedOut
}
