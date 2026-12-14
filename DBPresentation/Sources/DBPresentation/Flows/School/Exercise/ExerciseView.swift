//
//  ExerciseView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import SwiftUI

struct ExerciseView: View {
    @Environment(\.dbTheme) private var theme
    @State private var viewModel: ExerciseViewModel

    // MARK: - Initializer
    init(viewModel: ExerciseViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView {
            DBText(model: .init(instruction, type: .title2, isMultiline: true, bundle: .module))
                .accessibilityAddTraits(.isHeader)
            steps
            ForEach(viewModel.groups) { group in
                options(group)
            }
        } actions: {
            DBButton(model: viewModel.uiState.check) {
                Task { await viewModel.check() }
            }
            .disabled(!viewModel.canCheck)
        }
        .dbPopup(popup) {
            viewModel.acknowledge()
        }
    }

    private var instruction: LocalizedStringKey {
        switch viewModel.lesson.exercise {
        case .order: viewModel.uiState.orderKey
        case .classify: viewModel.uiState.classifyKey
        case .choice: viewModel.uiState.choiceKey
        }
    }

    private var popup: DBPopupModel? {
        switch viewModel.feedback {
        case .passed: viewModel.uiState.passedPopup
        case .retry: viewModel.uiState.retryPopup
        case .failed: viewModel.uiState.failedPopup
        case nil: nil
        }
    }

    // MARK: - Order
    @ViewBuilder
    private var steps: some View {
        ForEach(Array(viewModel.chosenSteps.enumerated()), id: \.element.id) { index, step in
            card("\(index + 1)", text: step.text, isSelected: true) {
                viewModel.remove(step.id)
            }
            if viewModel.wrongIDs.contains(step.id) {
                wrongMark
            }
        }
        ForEach(viewModel.remainingSteps) { step in
            card("+", text: step.text, isSelected: false) {
                viewModel.place(step.id)
            }
        }
    }

    // MARK: - Groups
    private func options(_ group: ExerciseGroup) -> some View {
        VStack(alignment: .leading, spacing: DBSpacing.space8) {
            DBText(model: .init("\(group.prompt)", type: .headline, isMultiline: true))
            ForEach(Array(group.options.enumerated()), id: \.element.id) { index, option in
                card(letter(index), text: option.text, isSelected: viewModel.picks[group.id] == option.id) {
                    viewModel.pick(option.id, for: group.id)
                }
            }
            if viewModel.wrongIDs.contains(group.id) {
                wrongMark
            }
        }
    }

    // MARK: - Parts
    private var wrongMark: some View {
        DBText(model: .init(
            viewModel.uiState.wrongKey,
            isMultiline: true,
            customColor: theme.colors.error,
            bundle: .module
        ))
    }

    private func letter(_ index: Int) -> String {
        let letters = ["A", "B", "C", "D"]
        return letters[index % letters.count]
    }

    private func card(_ letter: String, text: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        DBAnswerOptionCard(model: .init(
            letter: letter,
            title: .init("\(text)", isMultiline: true),
            isSelected: isSelected,
            action: action
        ))
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    NavigationStack {
        ExerciseView(viewModel: .init(
            lesson: PreviewRepository.lesson,
            user: .preview,
            router: SchoolRouter(),
            school: AppDependencies.preview.school
        ))
    }
}
#endif
