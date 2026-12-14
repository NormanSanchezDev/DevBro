//
//  LessonDefinitionSection.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

/// The definition of the concept, its analogy and, on demand, another way of seeing it.
struct LessonDefinitionSection: View {
    @Environment(\.locale) private var locale
    let viewModel: GuidedLessonViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            DBText(model: .init("school.guided.definition", type: .headline, bundle: .module))
            ForEach(viewModel.guide.definition, id: \.self) { sentence in
                DBText(model: .lesson(sentence))
            }
            if let analogy = viewModel.guide.analogy {
                callout(.lesson(analogy))
            }
            teacher
        }
    }

    // MARK: - Analogy
    private func callout(_ analogy: DBTextModel) -> some View {
        DBCallout(model: .init(
            title: .init("school.lesson.analogy", type: .headline, bundle: .module),
            description: analogy,
            type: .tip
        ))
    }

    // MARK: - Teacher
    @ViewBuilder
    private var teacher: some View {
        switch viewModel.teacher {
        case .idle:
            explainButton
        case .loading:
            HStack(spacing: DBSpacing.space12) {
                ProgressView()
                DBText(model: .init("school.lesson.preparing", isMultiline: true, bundle: .module))
            }
        case .ready(let explanation):
            VStack(alignment: .leading, spacing: DBSpacing.space8) {
                DBChip(model: .init(title: "school.guided.teacher", systemImage: "sparkles", bundle: .module))
                ForEach(explanation.sentences, id: \.self) { sentence in
                    DBText(model: .init("\(sentence)", isMultiline: true))
                }
                if let analogy = explanation.analogy {
                    callout(.init("\(analogy)", isMultiline: true))
                }
            }
        case .failed:
            DBText(model: .init("school.guided.teacher_unavailable", isMultiline: true, bundle: .module))
            explainButton
        }
    }

    private var explainButton: some View {
        DBButton(model: viewModel.uiState.explain) {
            Task { await viewModel.explain(language: locale.language.languageCode?.identifier ?? "en") }
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    LessonDefinitionSection(viewModel: .preview)
        .padding(DBSpacing.medium)
}
#endif
