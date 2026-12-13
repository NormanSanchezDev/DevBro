//
//  TouchPointRegistrationView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct TouchPointRegistrationView: View {

    @State var viewModel: TouchPointRegistrationViewModel

    // MARK: - Initializer
    public init(viewModel: TouchPointRegistrationViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
            DBImage(model: viewModel.uiState.signUpImage)
                .fixedSize(horizontal: false, vertical: false)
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
    TouchPointRegistrationView(viewModel: TouchPointRegistrationViewModel(session: .preview()))
}
#endif
