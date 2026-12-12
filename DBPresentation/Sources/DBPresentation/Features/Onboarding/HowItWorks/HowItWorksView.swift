//
//  HowItWorksView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct HowItWorksView: View {

    @State var viewModel: HowItWorksViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Initializer
    public init(viewModel: HowItWorksViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
            content
        } actions: {
            actions
        }
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        let uiState = viewModel.uiState
        ProgressView(value: Double(uiState.step + 1), total: Double(HowItWorksUI.stepCount)) {
            Text("intro_progress_count \(uiState.step + 1)", bundle: .module)
        }
        Group {
            if let code = uiState.code {
                DBCodeVisualizer(code: code)
                    .frame(minHeight: DBSize.size105)
            }
            if let example = uiState.example {
                DBText(model: example)
            }
        }
        .id(uiState.step)
        .transition(.opacity)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: uiState.step)
    }

    // MARK: - Actions
    @ViewBuilder
    private var actions: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        DBButton(model: viewModel.uiState.continueButton) {
            Task { await viewModel.next() }
        }
        .disabled(viewModel.busy)
        if !viewModel.uiState.isFirstStep {
            DBButton(model: viewModel.uiState.previousButton, onAction: viewModel.previous)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    HowItWorksView(viewModel: HowItWorksViewModel(session: .preview()))
}
#endif
