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
import DBShared

@MainActor
@Observable
final class MainContainerViewModel {
    private let session: AppSessionViewModel
    private let signOut: SignOutUseCase
    let user: AuthUser
    private(set) var message: FlowMessage?

    init(user: AuthUser, session: AppSessionViewModel, signOut: SignOutUseCase) {
        self.user = user
        self.session = session
        self.signOut = signOut
    }

    var learningLevel: LocalizedStringKey? {
        switch session.progress.completions[user.id] ?? nil {
        case .start: "level_start_summary"
        case .foundations: "level_foundations_summary"
        case .appliedPractice: "level_applied_summary"
        case nil: nil
        }
    }

    var busy: Bool { session.authenticating }
    var feedback: FlowMessage? { message ?? session.error }

    func leave() async {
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

struct MainContainerView: View {
    @State var viewModel: MainContainerViewModel

    var body: some View {
        FlowPage(header: .init(title: "main_title", subtitle: "main_summary", bundle: .module)) {
            if let name = viewModel.user.displayName ?? viewModel.user.email {
                DBText(model: .init(LocalizedStringKey(name), isMultiline: true))
            }
            if let recommendation = viewModel.learningLevel {
                DBText(model: .init(recommendation, isMultiline: true, bundle: .module))
            }
            FlowFeedback(message: viewModel.feedback, busy: viewModel.busy)
            DBButton(model: .init(title: "auth_sign_out", type: .tertiary, bundle: .module)) {
                Task { await viewModel.leave() }
            }
            .disabled(viewModel.busy)
        }
    }
}
