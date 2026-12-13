//
//  SettingsView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel

    // MARK: - Initializer
    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView(header: viewModel.uiState.header) {
            if let account = viewModel.account {
                DBText(model: .init("settings_account", type: .headline, bundle: .module))
                DBText(model: .init("\(account)", isMultiline: true))
            }
        } actions: {
            DBFlowFeedback(model: .init(busy: viewModel.busy))
            DBButton(model: viewModel.uiState.forgetButton) { viewModel.askToForget() }
                .disabled(viewModel.busy)
            DBButton(model: viewModel.uiState.signOutButton) {
                Task { await viewModel.leave() }
            }
            .disabled(viewModel.busy)
        }
        .dbPopup(viewModel.asksToForget ? viewModel.uiState.forgetPopup : nil) {
            Task { await viewModel.forgetMemories() }
        } onCancel: {
            viewModel.cancelForgetting()
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    SettingsView(viewModel: .init(
        user: .preview,
        session: .preview(root: .main),
        signOut: AppDependencies.preview.authentication.signOut,
        forget: AppDependencies.preview.assistant.forget
    ))
}
#endif
