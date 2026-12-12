import DBDesignSystem
import SwiftUI

struct QuizTutorialView: View {
    @State var viewModel: OnboardingPageViewModel

    var body: some View {
        OnboardingPage(viewModel: viewModel) {
            DBText(model: .init(viewModel.demonstrationIndex == 0 ? "tutorial_question_one" : "tutorial_question_two",
                                type: .headline, isMultiline: true, bundle: .module))
            ForEach(0..<2) { option in
                let title: LocalizedStringKey = viewModel.demonstrationIndex == 0
                    ? (option == 0 ? "tutorial_true" : "tutorial_false")
                    : (option == 0 ? "tutorial_number" : "tutorial_text")
                DBButtonCard(model: .init(title: title,
                                          checkState: viewModel.demonstrationChoice == option ? .checked : .unchecked,
                                          bundle: .module)) {
                    viewModel.selectDemonstration(option)
                }
            }
            DBButton(model: .init(title: "tutorial_next_example", type: .tertiary, bundle: .module),
                     onAction: viewModel.advanceDemonstration)
                .disabled(viewModel.demonstrationChoice == nil)
        }
    }
}

struct SeniorityAssignedView: View {
    @State var viewModel: OnboardingPageViewModel
    var body: some View { OnboardingPage(viewModel: viewModel) {} }
}

struct HowItWorksView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State var viewModel: OnboardingPageViewModel

    var body: some View {
        OnboardingPage(viewModel: viewModel) {
            let index = viewModel.introductionIndex
            ProgressView(value: Double(index + 1), total: 3) {
                Text("intro_progress_count \(index + 1)", bundle: .module)
            }
            Group {
                switch index {
                case 0:
                    CodeVisualizer(code: "let completed = 2\nlet goal = 3\nlet remaining = goal - completed")
                        .frame(minHeight: 105)
                case 1:
                    DBText(model: .init("intro_progress_example", isMultiline: true, bundle: .module))
                default:
                    DBText(model: .init("intro_explore_example", isMultiline: true, bundle: .module))
                }
            }
            .id(index)
            .transition(.opacity)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: index)
            if index > 0 {
                DBButton(model: .init(title: "flow_previous", type: .tertiary, bundle: .module),
                         onAction: viewModel.previousIntroduction)
            }
        }
    }
}

struct TouchPointRegistrationView: View {
    @State var viewModel: OnboardingPageViewModel
    var body: some View { OnboardingPage(viewModel: viewModel) {} }
}

private struct OnboardingPage<Content: View>: View {
    let viewModel: OnboardingPageViewModel
    @ViewBuilder let content: Content

    var body: some View {
        FlowPage(header: viewModel.uiState.header) {
            content
            FlowFeedback(message: viewModel.feedback, busy: viewModel.busy)
            DBButton(model: viewModel.uiState.button) {
                Task { await viewModel.next() }
            }
            .disabled(viewModel.busy)
        }
    }
}
