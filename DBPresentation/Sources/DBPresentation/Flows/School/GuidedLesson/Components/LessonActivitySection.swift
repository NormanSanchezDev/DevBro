//
//  LessonActivitySection.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

/// One activity: its mission, the way to answer it, the optional hint and the correction.
struct LessonActivitySection: View {
    @Environment(\.dbTheme) private var theme
    let activity: LessonActivity
    let viewModel: GuidedLessonViewModel

    var body: some View {
        let progress = viewModel.progress(of: activity)
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            DBText(model: .lesson(activity.title, type: .headline))
            DBText(model: .lesson(activity.mission))
            DBText(model: .init(
                "\(activity.instructions)",
                isMultiline: true,
                customColor: theme.colors.secondaryText
            ))
            answer(progress)
            hint(progress)
            if let result = progress.result {
                feedback(result)
            }
        }
        .onChange(of: progress.result) { _, result in
            guard let result else { return }
            AccessibilityNotification.Announcement(result.feedback).post()
        }
    }

    // MARK: - Answer
    @ViewBuilder
    private func answer(_ progress: ActivityProgress) -> some View {
        switch activity.interaction {
        case .choice(let options, _):
            code(progress)
            ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                optionCard(option, letter: letter(index), progress: progress)
            }
        case .arrange(_, let slots, let blocks):
            board(slots: slots, blocks: blocks, progress: progress)
            DBText(model: .init("school.guided.preview", type: .headline, bundle: .module))
            code(progress)
        }
    }

    @ViewBuilder
    private func code(_ progress: ActivityProgress) -> some View {
        let response: ActivityResponse? = switch activity.interaction {
        case .choice: progress.choiceID.map(ActivityResponse.choice)
        case .arrange: .arrange(progress.placements)
        }
        if let code = ActivityEvaluator.code(of: activity, with: response) {
            DBCodeVisualizer(code: code)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func optionCard(_ option: ActivityOption, letter: String, progress: ActivityProgress) -> some View {
        let isSelected = progress.choiceID == option.id
        let outcome: DBAnswerOutcome? = if isSelected, let result = progress.result {
            result.isCorrect ? .correct : .incorrect
        } else {
            nil
        }
        return DBAnswerOptionCard(model: .init(
            letter: letter,
            title: .init("\(option.text)", isMultiline: true),
            isSelected: isSelected,
            outcome: outcome
        ) {
            viewModel.choose(option.id, in: activity)
        })
    }

    private func board(slots: [ActivitySlot], blocks: [ExercisePiece], progress: ActivityProgress) -> some View {
        let text = Dictionary(blocks.map { ($0.id, $0.text) }) { first, _ in first }
        let placed = Set(progress.placements.values)
        return DBArrangeBoard(model: .init(
            slots: slots.map { slot in
                let blockID = progress.placements[slot.id]
                let outcome: DBAnswerOutcome? = progress.result.map {
                    $0.wrongSlotIDs.contains(slot.id) ? .incorrect : .correct
                }
                return DBArrangeSlot(
                    id: slot.id,
                    label: slot.label,
                    blockID: blockID,
                    text: blockID.flatMap { text[$0] },
                    outcome: outcome
                )
            },
            blocks: blocks.filter { !placed.contains($0.id) }.map { .init(id: $0.id, text: $0.text) },
            selectedID: progress.selectedBlockID,
            onSelect: { viewModel.select($0, in: activity) },
            onPlace: { viewModel.place($0, in: $1, of: activity) },
            onRemove: { viewModel.remove(from: $0, of: activity) }
        ))
    }

    private func letter(_ index: Int) -> String {
        let letters = ["A", "B", "C", "D"]
        return letters[index % letters.count]
    }

    // MARK: - Hint and feedback
    @ViewBuilder
    private func hint(_ progress: ActivityProgress) -> some View {
        if let hint = activity.hint, !progress.isSolved {
            if progress.showsHint {
                box(title: "school.guided.hint", text: hint, color: theme.colors.selection)
            } else {
                DBButton(model: viewModel.uiState.hint) {
                    viewModel.showHint(of: activity)
                }
            }
        }
    }

    private func feedback(_ result: ActivityResult) -> some View {
        box(
            title: result.isCorrect ? "school.guided.correct" : "school.guided.incorrect",
            text: result.feedback,
            color: result.isCorrect ? theme.colors.successBackground : theme.colors.warningBackground
        )
    }

    private func box(title: LocalizedStringKey, text: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: DBSpacing.space4) {
            DBText(model: .init(title, type: .headline, bundle: .module))
            DBText(model: .lesson(text))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DBSpacing.space16)
        .background(color, in: .rect(cornerRadius: DBRadius.radius14))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    ScrollView {
        LessonActivitySection(activity: PreviewRepository.arrangeActivity, viewModel: .preview)
            .padding(DBSpacing.medium)
    }
}
#endif
