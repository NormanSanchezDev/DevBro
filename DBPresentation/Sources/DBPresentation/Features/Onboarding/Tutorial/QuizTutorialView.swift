//
//  QuizTutorialView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import SwiftUI

public struct QuizTutorialView: View {

    @State var viewModel: QuizTutorialViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Initializer
    public init(viewModel: QuizTutorialViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        ScrollViewReader { proxy in
            DBBackground {
                ScrollView {
                    content
                }
            }
            .safeAreaInset(edge: .bottom) {
                actions
            }
            .onChange(of: viewModel.step) { _, step in
                guard let step else { return }
                withAnimation(reduceMotion ? nil : .smooth) {
                    proxy.scrollTo(step.target, anchor: .center)
                }
            }
        }
        .dbSpotlight(target: viewModel.step?.target, tip: viewModel.step?.tip) {
            viewModel.showNextTip()
        }
        .navigationBarBackButtonHidden(viewModel.step != nil)
        .task {
            await viewModel.startTour()
        }
    }

    // MARK: - Content
    private var content: some View {
        let uiState = viewModel.uiState

        return VStack(alignment: .leading) {
            DBText(model: uiState.title)
                .padding(.top, DBSpacing.space4)

            DBText(model: uiState.description)
                .padding(.top, DBSpacing.space8)

            DBQuestionCard(
                model: .init(
                    caption: uiState.progress,
                    questionTitle: .init(
                        LocalizedStringKey(uiState.question.title),
                        type: .title,
                        isBold: true,
                        textAlignment: .leading,
                        bundle: .module
                    ),
                    questionDescription: .init(
                        LocalizedStringKey(uiState.question.description),
                        type: .title2,
                        textAlignment: .leading,
                        bundle: .module
                    ),
                    questionCode: uiState.question.code,
                    disclaimer: uiState.disclaimer,
                    answers: answers
                )
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, DBSpacing.medium)
    }

    private var answers: [DBCheckModel] {
        viewModel.uiState.question.options.enumerated().map { index, option in
            DBCheckModel(
                title: .init(LocalizedStringKey(option.text), bundle: .module),
                state: option.isChecked ? .checked : .unchecked,
                onChange: { _ in viewModel.selectAnswer(at: index) }
            )
        }
    }

    // MARK: - Actions
    private var actions: some View {
        DBActionBar {
            DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
            DBButton(
                model: .init(title: viewModel.uiState.buttonTitle, bundle: .module),
                onAction: viewModel.finishTutorial
            )
            .disabled(!viewModel.canContinue)
            .dbSpotlightTarget(TutorialStep.continueButton)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    QuizTutorialView(viewModel: QuizTutorialViewModel(router: AppRouter()))
}
#endif
