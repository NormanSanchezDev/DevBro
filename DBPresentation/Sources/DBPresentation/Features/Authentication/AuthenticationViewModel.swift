//
//  AuthenticationViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import AuthenticationServices
import CryptoKit
import DBDomain
import Foundation
import Observation

@MainActor
@Observable
public final class AuthenticationViewModel {
    let mode: AuthMode
    let providers: [AuthProvider]
    private let session: AppSessionViewModel
    private let useCases: AuthenticationUseCases
    private let oauthURL: URL
    var email = ""
    var password = ""
    private var nonce: String?
    private(set) var message: FlowMessage?

    var busy: Bool { session.authenticating }
    var callbackMessage: FlowMessage? { session.error }

    public init(mode: AuthMode, session: AppSessionViewModel, useCases: AuthenticationUseCases,
         providers: [AuthProvider], oauthURL: URL) {
        self.mode = mode
        self.session = session
        self.useCases = useCases
        self.providers = providers
        self.oauthURL = oauthURL
    }

    public func submit() async {
        let credentials: SignInCredentials
        do { credentials = try .init(email: email, password: password) }
        catch { message = .invalidInput; return }
        guard session.beginAuthentication() else { return }
        message = nil
        do {
            if mode == .signUp {
                switch try await useCases.signUp.execute(credentials: credentials) {
                case .confirmationRequired(let userID):
                    if await session.registerPending(email: credentials.email, userID: userID, confirmation: true) {
                        password = ""
                    }
                    await session.finishAuthentication()
                case .authenticated(let authenticated):
                    _ = await session.registerPending(email: credentials.email, userID: authenticated.user.id, confirmation: false)
                    password = ""
                    await session.finishAuthentication(authenticated)
                }
            } else {
                let authenticated = try await useCases.signIn.execute(email: credentials.email, password: credentials.password)
                password = ""
                await session.finishAuthentication(authenticated)
            }
        } catch {
            await session.finishAuthentication()
            guard !(error is CancellationError) else { return }
            message = .init(authentication: error)
            if mode == .signIn, session.router.current == .signIn {
                password = ""
                session.showSignInError(.init(authentication: error))
            }
        }
    }

    /// Signs in with a browser-based provider.
    ///
    /// `authorize` receives the provider's authorization URL and the return URL,
    /// and returns the callback URL that the browser ended on.
    public func oauth(_ provider: AuthProvider, authorize: @MainActor (URL, URL) async throws -> URL) async {
        guard session.beginAuthentication() else { return }
        guard await session.prepareOAuth(mode == .signUp) else {
            await session.finishAuthentication()
            return
        }
        message = nil
        do {
            let authorization = try await useCases.provider.begin(provider)
            let callback = try await authorize(authorization, oauthURL)
            await session.receive(callback, fromBrowser: true)
            if session.authenticating {
                message = .linkFailed
                await session.finishAuthentication()
            }
        } catch {
            _ = await session.prepareOAuth(false)
            await session.finishAuthentication()
            if !(error is CancellationError) { message = .init(authentication: error) }
        }
    }

    public func prepareApple(_ request: ASAuthorizationAppleIDRequest) {
        let nonce = UUID().uuidString + UUID().uuidString
        self.nonce = nonce
        request.requestedScopes = [.email, .fullName]
        request.nonce = SHA256.hash(data: Data(nonce.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    public func completeApple(_ result: Result<ASAuthorization, any Error>) async {
        guard let nonce else { return }
        self.nonce = nil
        guard session.beginAuthentication() else { return }
        message = nil
        do {
            guard let credential = try result.get().credential as? ASAuthorizationAppleIDCredential,
                  let token = credential.identityToken.flatMap({ String(data: $0, encoding: .utf8) }) else {
                throw AuthenticationError.invalidCallback
            }
            let authenticated = try await useCases.provider.apple(idToken: token, nonce: nonce)
            await session.associateOAuthRegistration(authenticated, registering: mode == .signUp)
            await session.finishAuthentication(authenticated)
        } catch {
            await session.finishAuthentication()
            if (error as? ASAuthorizationError)?.code != .canceled {
                message = .init(authentication: error)
            }
        }
    }
}
