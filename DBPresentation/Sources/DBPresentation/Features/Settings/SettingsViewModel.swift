//
//  SettingsViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    let uiState = SettingsUI()
    private let user: AuthUser
    private let session: AppSessionViewModel
    private let signOut: SignOutUseCase
    private let forget: ForgetMemoriesUseCase
    private(set) var asksToForget = false

    // MARK: - Initializer
    init(user: AuthUser, session: AppSessionViewModel, signOut: SignOutUseCase, forget: ForgetMemoriesUseCase) {
        self.user = user
        self.session = session
        self.signOut = signOut
        self.forget = forget
    }

    var account: String? { user.email ?? user.displayName }
    var busy: Bool { session.authenticating }

    // MARK: - Actions
    func askToForget() {
        asksToForget = true
    }

    func cancelForgetting() {
        asksToForget = false
    }

    func forgetMemories() async {
        asksToForget = false
        do {
            try await forget.execute(ownerID: user.id)
        } catch {
            session.report(.storageFailed)
        }
    }

    func leave() async {
        guard session.beginAuthentication() else { return }
        do {
            try await signOut.execute()
            await session.finishSignOut()
        } catch {
            await session.finishAuthentication()
            session.report(.init(authentication: error))
        }
    }
}
