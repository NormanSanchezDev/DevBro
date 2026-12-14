//
//  GuidedLessonView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

struct GuidedLessonView: View {
    @Environment(\.dbTheme) private var theme
    @State private var viewModel: GuidedLessonViewModel

    // MARK: - Initializer
    init(viewModel: GuidedLessonViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView {
            header
            section
        } actions: {
            primaryAction
            if viewModel.canGoBack {
                DBButton(model: viewModel.uiState.back) {
                    viewModel.back()
                }
            }
        }
        .id(viewModel.index)
    }

    // MARK: - Header
    private var header: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space8) {
            DBChip(model: .init(title: viewModel.card.title, bundle: .module))
            DBText(model: .init("\(viewModel.level.title)", type: .title2, isMultiline: true))
                .accessibilityAddTraits(.isHeader)
            ProgressView(value: Double(viewModel.index + 1), total: Double(viewModel.steps.count))
                .tint(theme.colors.action)
                .accessibilityHidden(true)
            Text("school.guided.step \(viewModel.index + 1) \(viewModel.steps.count)", bundle: .module)
                .dbTypography(theme.typography.label)
                .foregroundStyle(theme.colors.secondaryText)
        }
    }

    // MARK: - Content
    @ViewBuilder
    private var section: some View {
        switch viewModel.step {
        case .definition:
            LessonDefinitionSection(viewModel: viewModel)
        case .concepts:
            LessonConceptsSection(concepts: viewModel.guide.concepts)
        case .example(let example):
            LessonExampleSection(example: example, viewModel: viewModel)
        case .check(let activity):
            LessonActivitySection(activity: activity, viewModel: viewModel)
        case .challenge(let activity, let number):
            Text("school.guided.challenge \(number) \(viewModel.guide.challenges.count)", bundle: .module)
                .dbTypography(theme.typography.label)
                .foregroundStyle(theme.colors.accent)
            LessonActivitySection(activity: activity, viewModel: viewModel)
        case .summary:
            LessonSummarySection(
                summary: viewModel.guide.summary,
                challenges: viewModel.guide.challenges,
                completion: viewModel.completion
            )
        }
    }

    // MARK: - Actions
    @ViewBuilder
    private var primaryAction: some View {
        switch viewModel.step {
        case .challenge(let activity, _) where !viewModel.progress(of: activity).isSolved:
            DBButton(model: viewModel.uiState.check) {
                viewModel.check(activity)
            }
            .disabled(!viewModel.canCheck(activity))
        case .summary:
            if viewModel.completion == .failed {
                DBButton(model: viewModel.uiState.retrySave) {
                    Task { await viewModel.complete() }
                }
            }
            DBButton(model: viewModel.uiState.finish) {
                viewModel.finish()
            }
            .disabled(viewModel.completion == .saving)
        default:
            DBButton(model: viewModel.uiState.next) {
                Task { await viewModel.advance() }
            }
            .disabled(!viewModel.canContinue)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    NavigationStack {
        GuidedLessonView(viewModel: .preview)
    }
}
#endif
