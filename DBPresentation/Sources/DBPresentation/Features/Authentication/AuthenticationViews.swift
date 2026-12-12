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








