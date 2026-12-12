import DBDesignSystem
import SwiftUI

struct QuizTutorialView: View {
    @State var viewModel: OnboardingPageViewModel
    
    init(viewModel: OnboardingPageViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        OnboardingPage(viewModel: viewModel) {
            DBText(
                model: .init(
                    getTitleForQuizTutorial(),
                    type: .headline, isMultiline: true, bundle: .module
                )
            )
            questionBuilder()
        } secondaryActions: {
            DBButton(
                model: .init(
                    title: "tutorial_next_example",
                    type: .tertiary,
                    bundle: .module
                ),
                onAction: viewModel.advanceDemonstration
            )
            .disabled(viewModel.demonstrationChoice == nil)
        }
    }
    
    private func getTitleForQuizTutorial() -> LocalizedStringKey {
        viewModel.demonstrationIndex == 0 ?
            "tutorial_question_one" : "tutorial_question_two"
    }
    
    private func questionBuilder() -> some View {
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
    }
}
