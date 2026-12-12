//
//  ErrorView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct ErrorView: View {

    @State var viewModel: ErrorViewModel

    // MARK: - Initializer
    public init(viewModel: ErrorViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
        } actions: {
            DBButton(model: viewModel.uiState.retryButton, onAction: viewModel.retry)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    ErrorView(viewModel: ErrorViewModel(router: AppRouter(), message: .invalidCredentials))
}
#endif
