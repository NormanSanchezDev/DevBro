//
//  ProviderAuthentication.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import AuthenticationServices
import CryptoKit
import DBDomain
import Foundation

/// The Apple and browser sign-in flows that Sign In and Sign Up share.
@MainActor
final class ProviderAuthentication {

    private let session: AppSessionViewModel
    private let useCases: AuthenticationUseCases
    private let oauthURL: URL
    private let registering: Bool
    private var nonce: String?

    // MARK: - Initializer
    init(session: AppSessionViewModel, useCases: AuthenticationUseCases, oauthURL: URL, registering: Bool) {
        self.session = session
        self.useCases = useCases
        self.oauthURL = oauthURL
        self.registering = registering
    }

    // MARK: - Browser
    /// Signs in with a browser-based provider.
    ///
    /// `authorize` receives the provider's authorization URL and the return URL,
    /// and returns the callback URL that the browser ended on.
    func signIn(
        with provider: AuthProvider,
        authorize: @MainActor (URL, URL) async throws -> URL,
        report: (FlowMessage?) -> Void
    ) async {
        guard session.beginAuthentication() else { return }
        guard await session.prepareOAuth(registering) else {
            await session.finishAuthentication()
            return
        }
        report(nil)
        do {
            let authorization = try await useCases.provider.begin(provider)
            let callback = try await authorize(authorization, oauthURL)
            await session.receive(callback, fromBrowser: true)
            if session.authenticating {
                report(.linkFailed)
                await session.finishAuthentication()
            }
        } catch {
            _ = await session.prepareOAuth(false)
            await session.finishAuthentication()
            if !(error is CancellationError) { report(.init(authentication: error)) }
        }
    }

    // MARK: - Apple
    func prepare(_ request: ASAuthorizationAppleIDRequest) {
        let nonce = UUID().uuidString + UUID().uuidString
        self.nonce = nonce
        request.requestedScopes = [.email, .fullName]
        request.nonce = SHA256.hash(data: Data(nonce.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    func complete(_ result: Result<ASAuthorization, any Error>, report: (FlowMessage?) -> Void) async {
        guard let nonce else { return }
        self.nonce = nil
        guard session.beginAuthentication() else { return }
        report(nil)
        do {
            guard let credential = try result.get().credential as? ASAuthorizationAppleIDCredential,
                  let token = credential.identityToken.flatMap({ String(data: $0, encoding: .utf8) }) else {
                throw AuthenticationError.invalidCallback
            }
            let authenticated = try await useCases.provider.apple(idToken: token, nonce: nonce)
            await session.associateOAuthRegistration(authenticated, registering: registering)
            await session.finishAuthentication(authenticated)
        } catch {
            await session.finishAuthentication()
            if (error as? ASAuthorizationError)?.code != .canceled {
                report(.init(authentication: error))
            }
        }
    }
}
