//
//  QuizView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

public struct QuizView: View {

    @State var viewModel: QuizViewModel
    @State private var retry = 0
    @Environment(\.locale) private var locale

    // MARK: - Initializer
    public init(viewModel: QuizViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage {
            content
        } actions: {
            actions
        }
        .id(viewModel.question?.id)
        .dbPopup(viewModel.phaseIntroduction.map(viewModel.uiState.introduction)) {
            Task { await viewModel.startPhase() }
        } onCancel: {
            Task { await viewModel.cancel() }
        }
        .navigationBarBackButtonHidden(viewModel.phaseIntroduction != nil)
        .task(id: retry) {
            await viewModel.load(language: locale.language.languageCode?.identifier ?? "en")
        }
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        if let question = viewModel.question {
            DBQuestionCard(
                model: .init(
                    caption: .init(
                        "assessment_progress \(viewModel.phase.rawValue) \(viewModel.questionInPhase) \(viewModel.phaseLength)",
                        type: .caption,
                        customColor: .secondary,
                        bundle: .module
                    ),
                    questionTitle: .init(
                        "\(question.statement)",
                        type: .title,
                        isBold: true,
                        textAlignment: .leading
                    ),
                    questionDescription: .init("\(question.context)", textAlignment: .leading),
                    questionCode: question.code,
                    disclaimer: viewModel.uiState.disclaimer(allowsMultipleSelection: question.allowsMultipleSelection),
                    answers: answers(to: question)
                )
            )
            .disabled(viewModel.busy)
        }
    }

    private func answers(to question: AssessmentQuestion) -> [DBAnswerOptionCardModel] {
        zip(viewModel.uiState.letters, question.options).map { letter, option in
            DBAnswerOptionCardModel(
                letter: letter,
                title: .init("\(option.text)", isMultiline: true),
                isSelected: viewModel.selection.contains(option.id),
                identifier: "answer_\(option.id)"
            ) {
                viewModel.select(option.id)
            }
        }
    }

    // MARK: - Actions
    @ViewBuilder
    private var actions: some View {
        if viewModel.question != nil {
            let index = viewModel.answeredCount
            DBButton(model: viewModel.uiState.continueButton) {
                Task { await viewModel.advance(expectedIndex: index) }
            }
            .disabled(viewModel.selection.isEmpty || viewModel.busy)
        } else if viewModel.feedback != nil {
            DBButton(model: viewModel.uiState.retryButton) { retry += 1 }
                .disabled(viewModel.busy)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    QuizView(viewModel: QuizViewModel(
        session: .preview(root: .quiz),
        useCases: AppDependencies.preview.assessment
    ))
}
#endif
