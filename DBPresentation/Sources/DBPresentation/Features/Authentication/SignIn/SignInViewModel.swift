//
//  SignInViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import AuthenticationServices
import DBDesignSystem
import DBDomain
import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
public final class SignInViewModel {

    public private(set) var uiState: SignInUI
    var email = ""
    var password = "" {
        didSet {
            if !password.isEmpty { isPasswordMissing = false }
        }
    }
    private(set) var message: FlowMessage?
    private var emailTouched = false
    private var isPasswordMissing = false
    let router: AppRouter
    private let session: AppSessionViewModel
    private let useCases: AuthenticationUseCases
    private let provider: ProviderAuthentication

    // MARK: - Initializer
    public init(
        session: AppSessionViewModel,
        useCases: AuthenticationUseCases,
        providers: [AuthProvider],
        oauthURL: URL
    ) {
        self.session = session
        self.router = session.router
        self.useCases = useCases
        self.uiState = .init(providers: providers)
        self.provider = .init(session: session, useCases: useCases, oauthURL: oauthURL, registering: false)
    }

    var busy: Bool { session.authenticating }
    var feedback: FlowMessage? { message ?? session.error }

    // MARK: - Fields
    var emailField: DBInputModel { uiState.email.showing(error: emailError) }

    var passwordField: DBInputModel { uiState.password.showing(error: passwordError) }

    var emailError: LocalizedStringKey? {
        emailTouched ? EmailAddressRule.issue(in: email)?.message : nil
    }

    var passwordError: LocalizedStringKey? {
        isPasswordMissing ? "password_error_empty" : nil
    }

    func emailDidEndEditing() {
        emailTouched = true
    }

    // MARK: - Email
    public func submit() async {
        emailTouched = true
        isPasswordMissing = password.isEmpty
        guard EmailAddressRule.issue(in: email) == nil,
              let credentials = try? SignInCredentials(email: email, password: password) else { return }
        guard session.beginAuthentication() else { return }
        message = nil
        do {
            let authenticated = try await useCases.signIn.execute(email: credentials.email, password: credentials.password)
            password = ""
            await session.finishAuthentication(authenticated)
        } catch {
            await session.finishAuthentication()
            guard !(error is CancellationError) else { return }
            message = .init(authentication: error)
            if router.current == .signIn {
                password = ""
                session.showSignInError(.init(authentication: error))
            }
        }
    }

    // MARK: - Providers
    public func signIn(with provider: AuthProvider, authorize: @MainActor (URL, URL) async throws -> URL) async {
        await self.provider.signIn(with: provider, authorize: authorize) { message = $0 }
    }

    public func prepareApple(_ request: ASAuthorizationAppleIDRequest) {
        provider.prepare(request)
    }

    public func completeApple(_ result: Result<ASAuthorization, any Error>) async {
        await provider.complete(result) { message = $0 }
    }
}
