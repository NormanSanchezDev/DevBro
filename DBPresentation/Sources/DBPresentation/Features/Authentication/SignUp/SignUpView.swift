//
//  SignUpView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import AuthenticationServices
import DBDesignSystem
import SwiftUI

public struct SignUpView: View {

    private enum Field {
        case email
        case password
        case confirmation
    }

    private static let domainCheckDelay = Duration.milliseconds(600)

    @State var viewModel: SignUpViewModel
    @State private var operation: Task<Void, Never>?
    @State private var editing: Set<Field> = []
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession

    // MARK: - Initializer
    public init(viewModel: SignUpViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
            content
        } actions: {
            actions
        }
        .dbPopup(viewModel.popup) {
            perform { await viewModel.confirmPopup() }
        } onCancel: {
            viewModel.dismissPopup()
        }
        .navigationBarBackButtonHidden(viewModel.busy)
        .task(id: viewModel.email) {
            guard (try? await Task.sleep(for: Self.domainCheckDelay)) != nil else { return }
            await viewModel.checkEmailDomain()
        }
        .onDisappear { operation?.cancel() }
    }

    // MARK: - Content
    private var content: some View {
        VStack(alignment: .leading, spacing: DBSpacing.small) {
            DBInput(model: viewModel.emailField, value: $viewModel.email) { isEditing in
                track(.email, isEditing: isEditing)
                if !isEditing { viewModel.emailDidEndEditing() }
            }
            DBInput(model: viewModel.uiState.password, value: $viewModel.password) { isEditing in
                track(.password, isEditing: isEditing)
            }
            if viewModel.showsRequirements {
                DBRequirementList(model: viewModel.requirements)
                    .transition(.opacity)
            }
            if viewModel.showsConfirmation {
                DBInput(model: viewModel.confirmationField, value: $viewModel.confirmation) { isEditing in
                    track(.confirmation, isEditing: isEditing)
                    if !isEditing { viewModel.confirmationDidEndEditing() }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: viewModel.showsRequirements)
        .animation(.snappy, value: viewModel.showsConfirmation)
    }

    // MARK: - Actions
    @ViewBuilder
    private var actions: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        if editing.isEmpty || viewModel.canSubmit {
            DBButton(model: viewModel.uiState.submitButton) {
                perform { await viewModel.submit() }
            }
            .disabled(!viewModel.canSubmit)
        }

        if editing.isEmpty {
            providerButtons
        }
    }

    private var providerButtons: some View {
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

    private func track(_ field: Field, isEditing: Bool) {
        if isEditing {
            editing.insert(field)
        } else {
            editing.remove(field)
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
    SignUpView(viewModel: SignUpViewModel(
        session: .preview(),
        useCases: AppDependencies.preview.authentication,
        providers: [.google, .apple],
        oauthURL: AppDependencies.preview.callbackURLs[1]
    ))
}
#endif
