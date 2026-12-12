//
//  MainContainerViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import DBDomain
import Observation
import SwiftUI

@MainActor
@Observable
public final class MainContainerViewModel {
    private let session: AppSessionViewModel
    private let signOut: SignOutUseCase
    let user: AuthUser
    private(set) var message: FlowMessage?

    public init(user: AuthUser, session: AppSessionViewModel, signOut: SignOutUseCase) {
        self.user = user
        self.session = session
        self.signOut = signOut
    }

    public var learningLevel: LocalizedStringKey? {
        switch session.progress.completions[user.id] ?? nil {
        case .start: "level_start_summary"
        case .foundations: "level_foundations_summary"
        case .appliedPractice: "level_applied_summary"
        case nil: nil
        }
    }

    public var busy: Bool { session.authenticating }
    public var feedback: FlowMessage? { message ?? session.error }

    public func leave() async {
        guard session.beginAuthentication() else { return }
        do {
            try await signOut.execute()
            await session.finishSignOut()
        } catch {
            message = .init(authentication: error)
            await session.finishAuthentication()
        }
    }
}
