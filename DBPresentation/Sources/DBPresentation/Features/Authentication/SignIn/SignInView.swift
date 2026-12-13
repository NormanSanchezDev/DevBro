//
//  SignInView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import AuthenticationServices
import DBDesignSystem
import SwiftUI

public struct SignInView: View {

    @State var viewModel: SignInViewModel
    @State private var operation: Task<Void, Never>?
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession

    // MARK: - Initializer
    public init(viewModel: SignInViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
            content
        } actions: {
            actions
        }
        .navigationBarBackButtonHidden(viewModel.busy)
        .onDisappear { operation?.cancel() }
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        DBInput(model: viewModel.emailField, value: $viewModel.email) { isEditing in
            if !isEditing { viewModel.emailDidEndEditing() }
        }
        DBInput(model: viewModel.passwordField, value: $viewModel.password)
    }

    // MARK: - Actions
    @ViewBuilder
    private var actions: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        DBButton(model: viewModel.uiState.submitButton) {
            perform { await viewModel.submit() }
        }
        .disabled(viewModel.busy)

        ForEach(viewModel.uiState.providers, id: \.self) { provider in
            switch provider {
            case .google:
                DBGoogleButton(model: viewModel.uiState.googleButton) {
                    perform {
                        await viewModel.signIn(with: provider, authorize: webAuthenticationSession.authorize)
                    }
                }
            case .linkedin:
                DBButton(model: .init(title: "auth_linkedin", type: .tertiary, bundle: .module)) {
                    perform {
                        await viewModel.signIn(with: provider, authorize: webAuthenticationSession.authorize)
                    }
                }
            case .apple:
                SignInWithAppleButton(.continue, onRequest: viewModel.prepareApple) { result in
                    perform { await viewModel.completeApple(result) }
                }
                .frame(height: DBSize.size52)
                .clipShape(Capsule())
            }
        }
    }

    private func perform(_ action: @escaping @MainActor () async -> Void) {
        guard operation == nil else { return }
        operation = Task {
            await action()
            operation = nil
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    SignInView(viewModel: SignInViewModel(
        session: .preview(),
        useCases: AppDependencies.preview.authentication,
        providers: [.google, .apple],
        oauthURL: AppDependencies.preview.callbackURLs[1]
    ))
}
#endif
