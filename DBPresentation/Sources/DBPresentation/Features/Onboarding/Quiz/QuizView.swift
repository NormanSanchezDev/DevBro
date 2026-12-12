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
        .dbPopup(viewModel.asksToStart ? viewModel.uiState.readyPopup : nil) {
            viewModel.confirmStart()
        } onCancel: {
            Task { await viewModel.cancel() }
        }
        .navigationBarBackButtonHidden(viewModel.asksToStart)
        .task(id: retry) {
            await viewModel.load(language: locale.language.languageCode?.identifier ?? "en")
        }
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        if let question = viewModel.question {
            let number = viewModel.answeredCount + 1
            DBQuestionCard(
                model: .init(
                    caption: .init(
                        "assessment_progress \(number) \(viewModel.phase)",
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
                    questionDescription: question.context.map {
                        .init("\($0)", type: .title2, textAlignment: .leading)
                    },
                    questionCode: question.pseudocode,
                    disclaimer: viewModel.uiState.disclaimer,
                    answers: answers(to: question)
                )
            )
            .disabled(viewModel.busy)
        }
    }

    private func answers(to question: AssessmentQuestion) -> [DBCheckModel] {
        question.options.map { option in
            DBCheckModel(
                title: .init("\(option.text)", isMultiline: true),
                state: viewModel.selection == option.id ? .checked : .unchecked,
                onChange: { _ in viewModel.select(option.id) },
                identifier: "answer_\(option.id)"
            )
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
            .disabled(viewModel.selection == nil || viewModel.busy)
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
