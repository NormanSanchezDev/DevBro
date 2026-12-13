//
//  QuizesView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

struct QuizesView: View {
    @State private var viewModel: QuizesViewModel

    // MARK: - Initializer
    init(viewModel: QuizesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView(header: viewModel.uiState.header) {
            ForEach(viewModel.summaries) { summary in
                DBButtonCard(model: viewModel.uiState.card(for: summary)) {
                    viewModel.open(summary.area)
                }
                .accessibilityIdentifier("quiz_\(summary.area.rawValue)")
            }
        }
        .task { await viewModel.load() }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    QuizesView(viewModel: .init(
        user: .preview,
        session: .preview(root: .main),
        router: MainRouter(),
        list: AppDependencies.preview.practice.list
    ))
}
#endif
