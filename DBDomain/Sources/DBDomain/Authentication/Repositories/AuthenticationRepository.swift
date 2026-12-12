import Foundation

public protocol AuthenticationRepository: Sendable {
    func signIn(email: String, password: String) async throws -> AuthSession
    func signUp(email: String, password: String) async throws -> SignUpResult
    func beginOAuth(_ provider: AuthProvider) async throws -> URL
    func completeCallback(_ url: URL) async throws -> AuthSession
    func signInWithApple(idToken: String, nonce: String) async throws -> AuthSession
    func signOut() async throws
    func getCurrentSession() async throws -> AuthSession?
    func observeAuthState() -> AsyncStream<AuthState>
    func resendConfirmation(email: String) async throws
}

public enum AuthenticationError: Error, Equatable, Sendable {
    case invalidInput
    case invalidCredentials
    case confirmationRequired
    case invalidCallback
    case unavailable
}
