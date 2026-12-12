//
//  EmailConfirmationViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Foundation
import Observation

@MainActor
@Observable
public final class EmailConfirmationViewModel {

    public private(set) var uiState: EmailConfirmationUI = .init()
    private(set) var message: FlowMessage?
    let router: AppRouter
    private let session: AppSessionViewModel
    private let resend: ResendConfirmationUseCase

    // MARK: - Initializer
    public init(session: AppSessionViewModel, resend: ResendConfirmationUseCase) {
        self.session = session
        self.router = session.router
        self.resend = resend
    }

    var busy: Bool { session.authenticating || session.saving }
    var feedback: FlowMessage? { session.error ?? message }
    var email: String? { session.progress.pendingEmail }

    // MARK: - Actions
    public func resendLink() async {
        guard let email, session.beginAuthentication() else { return }
        do {
            try await resend.execute(email: email)
            message = .emailSent
        } catch {
            message = .init(authentication: error)
        }
        await session.finishAuthentication()
    }

    public func restart() async {
        await session.restartOnboarding()
    }

    public func signIn() {
        guard !busy, router.current == .confirmation else { return }
        router.push(.signIn)
    }
}
