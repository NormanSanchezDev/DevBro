//
//  SupabaseAuthenticationDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation
import Supabase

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
        }), callback.user == nil, callback.password == nil else {
            throw CallbackError.unexpectedURL
        }
        let parameters = Self.parameters(of: callback)
        if parameters["error_code"] == "otp_expired" { throw CallbackError.expired }
        if parameters["error"] == "access_denied", parameters["error_code"] == nil { throw CancellationError() }
        guard callback.fragment == nil else { throw CallbackError.unexpectedURL }
        return try await client.auth.session(from: callback)
    }

    /// The parameters of both the query and the fragment: the server reports a failure in either.
    private static func parameters(of callback: URL) -> [String: String] {
        let components = URLComponents(url: callback, resolvingAgainstBaseURL: false)
        var fragment = URLComponents()
        fragment.percentEncodedQuery = components?.percentEncodedFragment
        let items = (components?.queryItems ?? []) + (fragment.queryItems ?? [])
        return Dictionary(items.compactMap { item in item.value.map { (item.name, $0) } },
                          uniquingKeysWith: { first, _ in first })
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

    enum CallbackError: Error { case unexpectedURL, expired }
}
