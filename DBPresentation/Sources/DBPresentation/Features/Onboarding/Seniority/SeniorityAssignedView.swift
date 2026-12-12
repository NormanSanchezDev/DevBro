//
//  SeniorityAssignedView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct SeniorityAssignedView: View {

    @State var viewModel: SeniorityAssignedViewModel
    @Environment(\.locale) private var locale

    // MARK: - Initializer
    public init(viewModel: SeniorityAssignedViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
            content
        } actions: {
            actions
        }
        .task { await viewModel.load(language: language) }
    }

    private var language: String { locale.language.languageCode?.identifier ?? "en" }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        let state = viewModel.uiState
        if let score = state.score {
            DBScoreCard(model: score)
        }
        if let insight = state.insight {
            DBText(model: insight)
        }
        ForEach(state.lists.indices, id: \.self) { index in
            DBInsightList(model: state.lists[index])
        }
    }

    // MARK: - Actions
    @ViewBuilder
    private var actions: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        DBButton(model: viewModel.uiState.button) {
            Task { await viewModel.next(language: language) }
        }
        .disabled(viewModel.busy)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    SeniorityAssignedView(viewModel: SeniorityAssignedViewModel(session: .preview(), useCases: AppDependencies.preview.assessment))
}
#endif
