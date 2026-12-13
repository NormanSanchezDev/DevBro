//
//  SignUpViewModel.swift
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
public final class SignUpViewModel {

    enum Failure: Equatable {
        case submission(FlowMessage)
        case provider(FlowMessage)
    }

    public private(set) var uiState: SignUpUI
    var email = "" {
        didSet {
            guard email != oldValue else { return }
            domainStatus = nil
            isEmailTaken = false
        }
    }
    var password = ""
    var confirmation = ""
    private(set) var failure: Failure?
    private(set) var domainStatus: EmailDomainStatus?
    private var isEmailTaken = false
    private var emailTouched = false
    private var confirmationTouched = false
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
    var feedback: FlowMessage? { session.error }

    // MARK: - Fields
    var emailField: DBInputModel { uiState.email.showing(error: emailError) }

    var confirmationField: DBInputModel { uiState.confirmation.showing(error: confirmationError) }

    var requirements: DBRequirementListModel { uiState.requirements(for: password) }

    var showsRequirements: Bool { !password.isEmpty }

    var showsConfirmation: Bool { PasswordRequirement.allSatisfied(by: password) }

    var canSubmit: Bool {
        EmailAddressRule.issue(in: email) == nil && !isEmailTaken
            && (domainStatus == .accepts || domainStatus == .unknown)
            && PasswordRequirement.allSatisfied(by: password)
            && confirmation == password && !busy
    }

    var emailError: LocalizedStringKey? {
        if isEmailTaken { return "email_error_taken" }
        guard emailTouched || !password.isEmpty else { return nil }
        if let issue = EmailAddressRule.issue(in: email) { return issue.message }
        return domainStatus == .rejects ? "email_error_domain" : nil
    }

    var confirmationError: LocalizedStringKey? {
        guard !confirmation.isEmpty, confirmation != password,
              confirmationTouched || !password.hasPrefix(confirmation) else { return nil }
        return "password_mismatch"
    }

    func emailDidEndEditing() {
        emailTouched = true
    }

    func confirmationDidEndEditing() {
        confirmationTouched = true
    }

    func checkEmailDomain() async {
        guard domainStatus == nil, EmailAddressRule.issue(in: email) == nil else { return }
        let checked = email
        let status = await useCases.validateEmailDomain.execute(email: checked)
        guard email == checked else { return }
        domainStatus = status
    }

    // MARK: - Popup
    var popup: DBPopupModel? {
        switch failure {
        case .submission(let message): uiState.submissionPopup(message: message)
        case .provider(let message): uiState.providerPopup(message: message)
        case nil: nil
        }
    }

    func dismissPopup() {
        failure = nil
    }

    func confirmPopup() async {
        let retries = if case .submission = failure { true } else { false }
        failure = nil
        if retries { await submit() }
    }

    // MARK: - Email
    public func submit() async {
        guard canSubmit, let credentials = try? SignUpCredentials(email: email, password: password),
              session.beginAuthentication() else { return }
        failure = nil
        do {
            switch try await useCases.signUp.execute(credentials: credentials) {
            case .confirmationRequired(let userID):
                if await session.registerPending(email: credentials.email, userID: userID, confirmation: true) {
                    clearPasswords()
                }
                await session.finishAuthentication()
            case .authenticated(let authenticated):
                _ = await session.registerPending(email: credentials.email, userID: authenticated.user.id, confirmation: false)
                clearPasswords()
                await session.finishAuthentication(authenticated)
            }
        } catch {
            await session.finishAuthentication()
            guard !(error is CancellationError) else { return }
            report(error)
        }
    }

    private func report(_ error: any Error) {
        if error as? AuthenticationError == .emailTaken {
            isEmailTaken = true
        } else {
            failure = .submission(.init(authentication: error))
        }
    }

    private func clearPasswords() {
        password = ""
        confirmation = ""
    }

    // MARK: - Providers
    public func signIn(with provider: AuthProvider, authorize: @MainActor (URL, URL) async throws -> URL) async {
        await self.provider.signIn(with: provider, authorize: authorize) { failure = $0.map(Failure.provider) }
    }

    public func prepareApple(_ request: ASAuthorizationAppleIDRequest) {
        provider.prepare(request)
    }

    public func completeApple(_ result: Result<ASAuthorization, any Error>) async {
        await provider.complete(result) { failure = $0.map(Failure.provider) }
    }
}
