//
//  LessonView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

struct LessonView: View {
    @Environment(\.locale) private var locale
    @Environment(\.dbTheme) private var theme
    @ScaledMetric(relativeTo: .largeTitle) private var drawingSize = DBSize.size52
    @State private var viewModel: LessonViewModel

    // MARK: - Initializer
    init(viewModel: LessonViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView {
            DBChip(model: .init(title: SchoolCard(viewModel.level.courseID).title, bundle: .module))
            DBText(model: .init("\(viewModel.level.title)", type: .title2, isMultiline: true))
                .accessibilityAddTraits(.isHeader)
            if let explanation = viewModel.lesson?.explanation {
                content(explanation)
            } else {
                preparing
            }
        } actions: {
            DBButton(model: viewModel.uiState.practice) {
                viewModel.practice()
            }
            .disabled(viewModel.lesson == nil)
        }
        .task {
            await viewModel.load(language: locale.language.languageCode?.identifier ?? "en")
        }
    }

    // MARK: - Content
    private var preparing: some View {
        VStack(spacing: DBSpacing.space12) {
            ProgressView()
            DBText(model: .init(viewModel.uiState.preparingKey, isMultiline: true, bundle: .module))
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func content(_ explanation: LessonExplanation) -> some View {
        if explanation.source == .curriculum {
            DBText(model: .init(viewModel.uiState.offlineKey, isMultiline: true, bundle: .module))
        }
        ForEach(Array(explanation.sentences.enumerated()), id: \.offset) { _, sentence in
            DBText(model: .init("\(sentence)", isMultiline: true))
        }
        if !explanation.illustrations.isEmpty {
            scene(explanation.illustrations)
        }
        if let analogy = explanation.analogy {
            DBCallout(model: .init(
                title: .init(viewModel.uiState.analogyKey, type: .headline, bundle: .module),
                description: .init("\(analogy)", isMultiline: true),
                type: .tip
            ))
        }
        section(viewModel.uiState.exampleKey, text: explanation.example)
        if let mission = explanation.mission {
            DBText(model: .init("\(mission)", type: .headline, isMultiline: true))
        }
    }

    private func scene(_ illustrations: [LessonIllustration]) -> some View {
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            DBText(model: .init(viewModel.uiState.pictureKey, type: .headline, isMultiline: true, bundle: .module))
            ForEach(Array(illustrations.enumerated()), id: \.offset) { _, illustration in
                HStack(spacing: DBSpacing.space16) {
                    Text(verbatim: illustration.symbol.emoji)
                        .font(.system(size: drawingSize))
                        .accessibilityHidden(true)
                    DBText(model: .init("\(illustration.caption)", isMultiline: true))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(DBSpacing.space16)
        .background(theme.colors.surface, in: .rect(cornerRadius: DBRadius.radius14))
    }

    @ViewBuilder
    private func section(_ title: LocalizedStringKey, text: String?) -> some View {
        if let text {
            VStack(alignment: .leading, spacing: DBSpacing.space4) {
                DBText(model: .init(title, type: .headline, isMultiline: true, bundle: .module))
                DBText(model: .init("\(text)", isMultiline: true))
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    NavigationStack {
        LessonView(viewModel: .init(
            level: PreviewRepository.level,
            user: .preview,
            router: SchoolRouter(),
            school: AppDependencies.preview.school,
            assessments: AppDependencies.preview.assessment.get
        ))
    }
}
#endif
