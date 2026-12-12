import Foundation

public struct SignInWithProviderUseCase: Sendable {
    private let repository: any AuthenticationRepository

    public init(repository: any AuthenticationRepository) {
        self.repository = repository
    }

    public func begin(_ provider: AuthProvider) async throws -> URL {
        try await repository.beginOAuth(provider)
    }

    public func complete(_ callback: URL) async throws -> AuthSession {
        try await repository.completeCallback(callback)
    }

    public func apple(idToken: String, nonce: String) async throws -> AuthSession {
        try await repository.signInWithApple(idToken: idToken, nonce: nonce)
    }
}
