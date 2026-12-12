//
//  AuthenticationRemoteDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//


import Foundation
import Supabase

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
