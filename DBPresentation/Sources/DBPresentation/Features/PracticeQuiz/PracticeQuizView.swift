//
//  PracticeQuizView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

struct PracticeQuizView: View {
    @State private var viewModel: PracticeQuizViewModel
    @State private var retry = 0
    @Environment(\.locale) private var locale

    // MARK: - Initializer
    init(viewModel: PracticeQuizViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView {
            content
        } actions: {
            actions
        }
        .id(viewModel.index)
        .navigationTitle(Text(viewModel.area.nameKey, bundle: .module))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: retry) {
            await viewModel.load(language: locale.language.languageCode?.identifier ?? "en")
        }
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        DBFlowFeedback(model: .init(busy: viewModel.busy))
        if let attempt = viewModel.attempt {
            DBScoreCard(model: viewModel.uiState.score(of: attempt))
        } else if let question = viewModel.question {
            DBQuestionCard(
                model: .init(
                    caption: .init(
                        "practice_progress \(viewModel.index + 1) \(viewModel.total)",
                        type: .caption,
                        customColor: .secondary,
                        bundle: .module
                    ),
                    questionTitle: .init("\(question.statement)", type: .title, isBold: true, textAlignment: .leading),
                    questionDescription: .init("\(question.context)", textAlignment: .leading),
                    questionCode: question.code,
                    disclaimer: viewModel.uiState.disclaimer(allowsMultipleSelection: question.allowsMultipleSelection),
                    answers: answers(to: question)
                )
            )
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
        if viewModel.attempt != nil {
            DBButton(model: viewModel.uiState.doneButton) { viewModel.close() }
        } else if viewModel.question != nil {
            DBButton(model: viewModel.uiState.continueButton) {
                Task { await viewModel.advance() }
            }
            .disabled(viewModel.selection.isEmpty || viewModel.busy)
        } else if viewModel.failed {
            DBButton(model: viewModel.uiState.retryButton) { retry += 1 }
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    PracticeQuizView(viewModel: .init(
        area: .concurrency,
        user: .preview,
        session: .preview(root: .main),
        router: MainRouter(),
        practice: AppDependencies.preview.practice,
        assessments: AppDependencies.preview.assessment.get
    ))
}
#endif
