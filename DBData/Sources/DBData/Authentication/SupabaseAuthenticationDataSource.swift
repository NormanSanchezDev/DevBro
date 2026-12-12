import Foundation
import Supabase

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

public enum SupabaseClientProvider {
    public static func makeClient(configuration: SupabaseConfiguration) -> SupabaseClient {
        SupabaseClient(
            supabaseURL: configuration.projectURL,
            supabaseKey: configuration.publishableKey,
            options: .init(auth: .init(flowType: .pkce, emitLocalSessionAsInitialSession: true))
        )
    }
}

protocol AuthenticationRemoteDataSource: Sendable {
    func signIn(email: String, password: String) async throws -> Session
    func signUp(email: String, password: String) async throws -> AuthResponse
    func beginOAuth(_ provider: Provider) throws -> URL
    func complete(_ callback: URL) async throws -> Session
    func signInWithApple(idToken: String, nonce: String) async throws -> Session
    func signOut() async throws
    func currentSession() async throws -> Session
    func states() -> AsyncStream<(event: AuthChangeEvent, session: Session?)>
    func resend(email: String) async throws
}

public struct SupabaseAuthenticationDataSource: AuthenticationRemoteDataSource {
    private let client: SupabaseClient
    private let configuration: SupabaseConfiguration

    public init(client: SupabaseClient, configuration: SupabaseConfiguration) {
        self.client = client
        self.configuration = configuration
    }

    func signIn(email: String, password: String) async throws -> Session {
        try await client.auth.signIn(email: email, password: password)
    }

    func signUp(email: String, password: String) async throws -> AuthResponse {
        try await client.auth.signUp(email: email, password: password, redirectTo: configuration.confirmationURL)
    }

    func beginOAuth(_ provider: Provider) throws -> URL {
        try client.auth.getOAuthSignInURL(provider: provider, redirectTo: configuration.oauthURL)
    }

    func complete(_ callback: URL) async throws -> Session {
        guard [configuration.confirmationURL, configuration.oauthURL].contains(where: {
            $0.scheme == callback.scheme && $0.host == callback.host && $0.port == callback.port && $0.path == callback.path
        }), callback.user == nil, callback.password == nil, callback.fragment == nil else {
            throw CallbackError.unexpectedURL
        }
        return try await client.auth.session(from: callback)
    }

    func signInWithApple(idToken: String, nonce: String) async throws -> Session {
        try await client.auth.signInWithIdToken(credentials: .init(provider: .apple, idToken: idToken, nonce: nonce))
    }

    func signOut() async throws {
        try await client.auth.signOut(scope: .local)
    }

    func currentSession() async throws -> Session { try await client.auth.session }

    func states() -> AsyncStream<(event: AuthChangeEvent, session: Session?)> { client.auth.authStateChanges }

    func resend(email: String) async throws {
        try await client.auth.resend(email: email, type: .signup, emailRedirectTo: configuration.confirmationURL)
    }

    enum CallbackError: Error { case unexpectedURL }
}
