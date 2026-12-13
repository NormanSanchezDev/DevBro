//
//  HomeView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

struct HomeView: View {
    @State private var viewModel: HomeViewModel

    // MARK: - Initializer
    init(viewModel: HomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView(header: viewModel.uiState.header) {
            if let name = viewModel.name {
                DBText(model: .init("\(name)", type: .headline, isMultiline: true))
            }
            if let recommendation = viewModel.learningLevel {
                DBText(model: .init(recommendation, isMultiline: true, bundle: .module))
            }
        } actions: {
            DBButton(model: viewModel.uiState.chatButton) { viewModel.openChat() }
            DBButton(model: viewModel.uiState.quizzesButton) { viewModel.openQuizzes() }
        }
        .task { await viewModel.load() }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    HomeView(viewModel: .init(
        user: .preview,
        session: .preview(root: .main),
        router: MainRouter(),
        assessments: AppDependencies.preview.assessment.get
    ))
}
#endif
