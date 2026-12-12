//
//  EmailConfirmationViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import Observation
import Foundation
import DBDomain
import DBShared

@MainActor
@Observable
final class EmailConfirmationViewModel {
    private let session: AppSessionViewModel
    private let resend: ResendConfirmationUseCase
    private(set) var message: FlowMessage?

    init(session: AppSessionViewModel, resend: ResendConfirmationUseCase) {
        self.session = session
        self.resend = resend
    }

    var busy: Bool { session.authenticating || session.saving }
    var feedback: FlowMessage? { session.error ?? message }
    var email: String? { session.progress.pendingEmail }

    func resendLink() async {
        guard let email, session.beginAuthentication() else { return }
        do {
            try await resend.execute(email: email)
            message = .emailSent
        } catch {
            message = .init(authentication: error)
        }
        await session.finishAuthentication()
    }

    func restart() async { await session.restartOnboarding() }

    func signIn() {
        guard !busy, session.router.current == .confirmation else { return }
        session.router.push(.signIn)
    }
}
