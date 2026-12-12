//
//  SignUpViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import AuthenticationServices
import DBDomain
import Foundation
import Observation

@MainActor
@Observable
public final class SignUpViewModel {

    public private(set) var uiState: SignUpUI
    var email = ""
    var password = ""
    private(set) var message: FlowMessage?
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
        self.provider = .init(session: session, useCases: useCases, oauthURL: oauthURL, registering: true)
    }

    var busy: Bool { session.authenticating }
    var feedback: FlowMessage? { message ?? session.error }

    // MARK: - Email
    public func submit() async {
        let credentials: SignInCredentials
        do { credentials = try .init(email: email, password: password) }
        catch { message = .invalidInput; return }
        guard session.beginAuthentication() else { return }
        message = nil
        do {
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
        } catch {
            await session.finishAuthentication()
            guard !(error is CancellationError) else { return }
            message = .init(authentication: error)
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
