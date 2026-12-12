//
//  AuthenticationRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public protocol AuthenticationRepository: Sendable {
    func signIn(
        email: String,
        password: String
    ) async throws -> AuthSession
    func signUp(
        email: String,
        password: String
    ) async throws -> SignUpResult
    func signInWithApple(
        idToken: String,
        nonce: String
    ) async throws -> AuthSession
    func resendConfirmation(email: String) async throws
    func beginOAuth(_ provider: AuthProvider) async throws -> URL
    func completeCallback(_ url: URL) async throws -> AuthSession
    func signOut() async throws
    func getCurrentSession() async throws -> AuthSession?
    func observeAuthState() -> AsyncStream<AuthState>
    
}
