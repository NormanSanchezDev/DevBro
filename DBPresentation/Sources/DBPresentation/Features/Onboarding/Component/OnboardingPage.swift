//
//  OnboardingPage.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

struct OnboardingPage<Content: View>: View {
    let viewModel: OnboardingPageViewModel
    @ViewBuilder let content: Content

    init(viewModel: OnboardingPageViewModel, @ViewBuilder content: () -> Content) {
        self.viewModel = viewModel
        self.content = content()
    }
    
    var body: some View {
        DBFlowPage(header: viewModel.uiState.header) {
            content
            DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
            DBButton(model: viewModel.uiState.button) {
                Task { await viewModel.next() }
            }
            .disabled(viewModel.busy)
        }
    }
}
