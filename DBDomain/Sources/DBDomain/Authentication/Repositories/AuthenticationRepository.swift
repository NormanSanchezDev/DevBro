//
//  Untitled.swift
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

    func signIn(
        with provider: AuthProvider
    ) async throws -> AuthSession

    func signUp(
        email: String,
        password: String
    ) async throws -> SignUpResult

    func signOut() async throws

    func getCurrentSession() async throws -> AuthSession?

    func observeAuthState() -> AsyncStream<AuthState>

    func resendConfirmation(email: String) async throws
}
