//
//  EmailConfirmationView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct EmailConfirmationView: View {

    @State var viewModel: EmailConfirmationViewModel

    // MARK: - Initializer
    public init(viewModel: EmailConfirmationViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
            content
        } actions: {
            actions
        }
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        if let email = viewModel.email {
            DBText(model: .init(LocalizedStringKey(email), isMultiline: true))
        }
    }

    // MARK: - Actions
    @ViewBuilder
    private var actions: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        DBButton(model: viewModel.uiState.resendButton) {
            Task { await viewModel.resendLink() }
        }
        .disabled(viewModel.email == nil || viewModel.busy)

        DBButton(model: viewModel.uiState.signInButton, onAction: viewModel.signIn)
            .disabled(viewModel.busy)

        DBButton(model: viewModel.uiState.restartButton) {
            Task { await viewModel.restart() }
        }
        .disabled(viewModel.busy)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    EmailConfirmationView(viewModel: EmailConfirmationViewModel(
        session: .preview(),
        resend: AppDependencies.preview.authentication.resend
    ))
}
#endif
