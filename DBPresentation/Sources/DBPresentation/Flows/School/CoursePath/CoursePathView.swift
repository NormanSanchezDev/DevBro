//
//  CoursePathView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import SwiftUI

struct CoursePathView: View {
    @Environment(\.locale) private var locale
    @State private var viewModel: CoursePathViewModel

    // MARK: - Initializer
    init(viewModel: CoursePathViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView {
            DBComplexCard(model: viewModel.card.model)
            if viewModel.hasFailed {
                DBText(model: .init(viewModel.uiState.failureKey, isMultiline: true, bundle: .module))
                DBButton(model: viewModel.uiState.retry) {
                    Task { await load() }
                }
            } else if viewModel.steps.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity)
            } else {
                DBLearningPath(model: .init(nodes: viewModel.nodes, tint: viewModel.card.artwork.tint) { level in
                    viewModel.open(level)
                })
            }
        }
        .task { await load() }
    }

    private func load() async {
        await viewModel.load(language: locale.language.languageCode?.identifier ?? "en")
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    NavigationStack {
        CoursePathView(viewModel: .init(
            course: .programmingFoundations,
            user: .preview,
            router: SchoolRouter(),
            school: AppDependencies.preview.school
        ))
    }
}
#endif
