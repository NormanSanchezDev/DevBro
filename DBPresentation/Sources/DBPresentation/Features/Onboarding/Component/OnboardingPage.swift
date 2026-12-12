import SwiftUI
import DBDesignSystem

/// The shared shape of the onboarding steps.
///
/// The primary button comes from the view model and sits in the bottom actions,
/// followed by any secondary actions of the step.
struct OnboardingPage<Content: View, SecondaryActions: View>: View {
    let viewModel: OnboardingPageViewModel
    private let content: Content
    private let secondaryActions: SecondaryActions

    init(
        viewModel: OnboardingPageViewModel,
        @ViewBuilder content: () -> Content,
        @ViewBuilder secondaryActions: () -> SecondaryActions
    ) {
        self.viewModel = viewModel
        self.content = content()
        self.secondaryActions = secondaryActions()
    }

    var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
            content
        } actions: {
            DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
            DBButton(model: viewModel.uiState.button) {
                Task { await viewModel.next() }
            }
            .disabled(viewModel.busy)
            secondaryActions
        }
    }
}

extension OnboardingPage where SecondaryActions == EmptyView {
    init(viewModel: OnboardingPageViewModel, @ViewBuilder content: () -> Content) {
        self.init(viewModel: viewModel, content: content) {
            EmptyView()
        }
    }
}
