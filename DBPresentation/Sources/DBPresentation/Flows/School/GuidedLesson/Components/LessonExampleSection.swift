//
//  LessonExampleSection.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

/// A worked example: the mission, its code, the execution step by step and why it works.
struct LessonExampleSection: View {
    @Environment(\.dbTheme) private var theme
    let example: CodeExample
    let viewModel: GuidedLessonViewModel

    var body: some View {
        let current = viewModel.traceStep(of: example)
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            DBText(model: .lesson(example.title, type: .headline))
            DBText(model: .lesson(example.mission))
            DBCodeVisualizer(code: example.code, highlightedLine: current?.step.line)
                .fixedSize(horizontal: false, vertical: true)
            if !example.trace.isEmpty {
                trace(current)
            }
            ForEach(example.explanation, id: \.self) { sentence in
                HStack(alignment: .firstTextBaseline, spacing: DBSpacing.space8) {
                    Text(verbatim: "•")
                        .accessibilityHidden(true)
                    DBText(model: .lesson(sentence))
                }
            }
        }
    }

    // MARK: - Trace
    private func trace(_ current: (position: Int, step: TraceStep)?) -> some View {
        VStack(alignment: .leading, spacing: DBSpacing.space8) {
            if let current {
                Text("school.guided.trace_step \(current.position + 1) \(example.trace.count)", bundle: .module)
                    .dbTypography(theme.typography.label)
                    .foregroundStyle(theme.colors.secondaryText)
                DBText(model: .init("\(current.step.values)", type: .headline, isMultiline: true))
                DBText(model: .init("\(current.step.note)", isMultiline: true))
            }
            DBButton(model: .init(
                title: traceTitle(current),
                type: .secondary,
                systemImage: "play.fill",
                bundle: .module
            )) {
                viewModel.advanceTrace(of: example)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DBSpacing.space16)
        .background(theme.colors.surface, in: .rect(cornerRadius: DBRadius.radius14))
    }

    private func traceTitle(_ current: (position: Int, step: TraceStep)?) -> LocalizedStringKey {
        guard let current else { return "school.guided.trace_start" }
        return current.position == example.trace.count - 1
            ? "school.guided.trace_restart"
            : "school.guided.trace_next"
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    LessonExampleSection(example: PreviewRepository.example, viewModel: .preview)
        .padding(DBSpacing.medium)
}
#endif
