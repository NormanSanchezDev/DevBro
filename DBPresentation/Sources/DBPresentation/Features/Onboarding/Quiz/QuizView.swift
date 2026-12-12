//
//  QuizView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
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
        DBFlowPage(header: viewModel.uiState.header) {
            content
        } actions: {
            actions
        }
        .task(id: retry) {
            await viewModel.load(language: locale.language.languageCode?.identifier == "es" ? "Spanish" : "English")
        }
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        if let question = viewModel.question {
            let index = viewModel.index
            ProgressView(value: Double(index + 1), total: Double(viewModel.total)) {
                Text("quiz_progress \(index + 1) \(viewModel.total)", bundle: .module)
            }
            if let code = question.swiftCode, !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                DBCodeVisualizer(code: code).frame(minHeight: DBSize.size132)
            }
            ForEach(question.options.indices, id: \.self) { option in
                DBCheck(model: .init(
                    title: .init(LocalizedStringKey(question.options[option])),
                    state: viewModel.selection == option ? .checked : .unchecked,
                    onChange: { _ in viewModel.select(option) }
                ))
                .frame(maxWidth: .infinity, alignment: .leading)
                .disabled(viewModel.busy)
            }
        }
    }

    // MARK: - Actions
    @ViewBuilder
    private var actions: some View {
        if viewModel.question != nil {
            let index = viewModel.index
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
        generate: AppDependencies.preview.onboarding.quiz
    ))
}
#endif
