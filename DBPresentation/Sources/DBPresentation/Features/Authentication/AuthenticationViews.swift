import AuthenticationServices
import DBDesignSystem
import DBDomain
import SwiftUI

struct SignInView: View {
    let viewModel: AuthenticationViewModel
    var body: some View { AuthenticationForm(viewModel: viewModel) }
}

struct SignUpView: View {
    let viewModel: AuthenticationViewModel
    var body: some View { AuthenticationForm(viewModel: viewModel) }
}

private struct AuthenticationForm: View {
    @State var viewModel: AuthenticationViewModel
    @State private var browser = OAuthBrowser()
    @State private var operation: Task<Void, Never>?

    var body: some View {
        @Bindable var model = viewModel
        let registering = model.mode == .signUp
        FlowPage(header: .init(title: registering ? "auth_sign_up" : "auth_sign_in",
                               subtitle: registering ? "auth_sign_up_summary" : "auth_sign_in_summary", bundle: .module)) {
            DBInput(model: .init(title: "auth_email", kind: .email, bundle: .module), value: $model.email)
            DBInput(model: .init(title: "auth_password", kind: registering ? .newPassword : .password, bundle: .module),
                    value: $model.password)
            FlowFeedback(message: model.message ?? model.callbackMessage, busy: model.busy)
            DBButton(model: .init(title: registering ? "auth_sign_up" : "auth_sign_in", bundle: .module)) {
                perform { await model.submit() }
            }
            .disabled(model.busy)

            ForEach(model.providers, id: \.self) { provider in
                switch provider {
                case .google, .linkedin:
                    DBButton(model: .init(title: provider == .google ? "auth_google" : "auth_linkedin",
                                          type: .tertiary, bundle: .module)) {
                        perform { await model.oauth(provider, browser: browser) }
                    }
                    .disabled(model.busy)
                case .apple:
                    SignInWithAppleButton(.continue, onRequest: model.prepareApple) { result in
                        perform { await model.completeApple(result) }
                    }
                    .frame(minHeight: 44)
                    .disabled(model.busy)
                }
            }
        }
        .navigationBarBackButtonHidden(model.busy)
        .onDisappear { operation?.cancel() }
    }

    private func perform(_ action: @escaping @MainActor () async -> Void) {
        guard operation == nil else { return }
        operation = Task {
            await action()
            operation = nil
        }
    }
}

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

struct EmailConfirmationView: View {
    @State var viewModel: EmailConfirmationViewModel

    var body: some View {
        FlowPage(header: .init(title: "auth_confirmation_title", subtitle: "auth_confirmation_summary", bundle: .module)) {
            if let email = viewModel.email {
                DBText(model: .init(LocalizedStringKey(email), isMultiline: true))
            }
            FlowFeedback(message: viewModel.feedback, busy: viewModel.busy)
            DBButton(model: .init(title: "auth_resend", bundle: .module)) {
                Task { await viewModel.resendLink() }
            }
            .disabled(viewModel.email == nil || viewModel.busy)
            DBButton(model: .init(title: "auth_sign_in", type: .tertiary, bundle: .module), onAction: viewModel.signIn)
                .disabled(viewModel.busy)
            DBButton(model: .init(title: "auth_back_to_welcome", type: .tertiary, bundle: .module)) {
                Task { await viewModel.restart() }
            }
            .disabled(viewModel.busy)
        }
    }
}

struct ErrorViewModel {
    let message: FlowMessage
    let retry: @MainActor () -> Void
}

struct ErrorView: View {
    let viewModel: ErrorViewModel

    var body: some View {
        FlowPage(header: .init(title: "auth_error_title", subtitle: viewModel.message.text, bundle: .module)) {
            DBButton(model: .init(title: "flow_retry", bundle: .module), onAction: viewModel.retry)
        }
    }
}
