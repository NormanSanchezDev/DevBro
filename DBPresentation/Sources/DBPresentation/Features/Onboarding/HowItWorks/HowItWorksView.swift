//
//  HowItWorksView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct HowItWorksView: View {

    @State var viewModel: HowItWorksViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Initializer
    public init(viewModel: HowItWorksViewModel) {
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
        .dbPopup(viewModel.showsIntroduction ? viewModel.uiState.introduction : nil) {
            viewModel.dismissIntroduction()
        }
        .navigationBarBackButtonHidden(viewModel.step != nil)
    }

    // MARK: - Content
    private var content: some View {
        let uiState = viewModel.uiState

        return DBQuestionCard(
            model: .init(
                questionTitle: uiState.questionTitle,
                questionDescription: uiState.questionDescription,
                questionCode: uiState.code,
                disclaimer: uiState.disclaimer,
                answers: answers
            )
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(DBSpacing.medium)
    }

    private var answers: [DBAnswerOptionCardModel] {
        zip(viewModel.uiState.letters, viewModel.uiState.answers).enumerated().map { index, pair in
            let (letter, answer) = pair
            return DBAnswerOptionCardModel(
                letter: letter,
                title: .init("\(answer)"),
                isSelected: viewModel.uiState.selectedAnswer == index,
                identifier: "intro_answer_\(index)"
            ) {
                viewModel.selectAnswer(at: index)
            }
        }
    }

    // MARK: - Actions
    private var actions: some View {
        DBActionBar {
            DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
            DBButton(model: viewModel.uiState.continueButton) {
                Task { await viewModel.finish() }
            }
            .disabled(!viewModel.canContinue)
            .dbSpotlightTarget(HowItWorksStep.progress)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    HowItWorksView(viewModel: HowItWorksViewModel(session: .preview()))
}
#endif
