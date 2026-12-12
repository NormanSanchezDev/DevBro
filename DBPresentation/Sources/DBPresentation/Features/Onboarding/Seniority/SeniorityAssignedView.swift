//
//  SeniorityAssignedView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct SeniorityAssignedView: View {

    @State var viewModel: SeniorityAssignedViewModel

    // MARK: - Initializer
    public init(viewModel: SeniorityAssignedViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
        } actions: {
            actions
        }
    }

    // MARK: - Actions
    @ViewBuilder
    private var actions: some View {
        DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
        DBButton(model: viewModel.uiState.button) {
            Task { await viewModel.next() }
        }
        .disabled(viewModel.busy)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    SeniorityAssignedView(viewModel: SeniorityAssignedViewModel(session: .preview()))
}
#endif
