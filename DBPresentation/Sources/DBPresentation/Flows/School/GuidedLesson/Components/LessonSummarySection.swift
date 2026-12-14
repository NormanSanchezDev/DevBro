//
//  LessonSummarySection.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

/// What was learned and the result of the level.
struct LessonSummarySection: View {
    @Environment(\.dbTheme) private var theme
    let summary: [String]
    let challenges: [LessonActivity]
    let completion: GuidedLessonViewModel.Completion?

    var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            result
            DBText(model: .init("school.guided.learned", type: .headline, bundle: .module))
            ForEach(summary, id: \.self) { sentence in
                DBText(model: .lesson(sentence))
            }
            ForEach(challenges) { challenge in
                HStack(spacing: DBSpacing.space8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(theme.colors.successText)
                        .accessibilityHidden(true)
                    DBText(model: .lesson(challenge.title))
                }
            }
        }
    }

    @ViewBuilder
    private var result: some View {
        switch completion {
        case .saved:
            DBText(model: .init("school.exercise.passed.title", type: .title2, isMultiline: true, bundle: .module))
        case .failed:
            DBText(model: .init(
                "school.exercise.failed.message",
                isMultiline: true,
                customColor: theme.colors.error,
                bundle: .module
            ))
        case .saving, nil:
            ProgressView()
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    LessonSummarySection(summary: ["Loops repeat."], challenges: [PreviewRepository.arrangeActivity],
                         completion: .saved)
        .padding(DBSpacing.medium)
}
#endif
