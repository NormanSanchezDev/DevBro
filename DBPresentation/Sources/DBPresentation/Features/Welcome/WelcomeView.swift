//
//  WelcomeView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI
import DBDesignSystem

public struct WelcomeView: View {
    
    @State private var viewModel: WelcomeViewModel

    //MARK: - Init function
    public init(viewModel: WelcomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    // MARK: - Body
    public var body: some View {
        DBBackground {
            ViewThatFits(in: .vertical) {
                welcomeContent
                ScrollView {
                    welcomeContent
                }
            }
            
        }.safeAreaInset(edge: .bottom, content: {
            VStack(spacing: DBSpacing.space8) {
                DBFlowFeedback(
                    model: .init(
                        message: viewModel.feedback,
                        busy: viewModel.busy
                    )
                )
                startButton
                addSignInIfNeeded
            }
            .padding(.horizontal, DBSpacing.small)
        })
    }
    
    @ViewBuilder
    private var addSignInIfNeeded: some View {
        if viewModel.showsSignIn {
            DBButton(
                model: .init(
                    title: "auth_existing_account",
                    type: .tertiary,
                    bundle: .module
                ),
                onAction: viewModel.signIn
            )
            .disabled(viewModel.busy)
        }
    }

    private var welcomeContent: some View {
        VStack(alignment: .leading) {
            DBImage(model: viewModel.uiState.imageModel)
                .frame(maxWidth: .infinity, maxHeight: DBSize.size200)
            DBHeaderView(model: viewModel.uiState.headerModel)
            DBPlaceholder(model: viewModel.uiState.disclaimerAI)
                .frame(maxWidth: .infinity)
                .padding(.top, DBSpacing.space16)
        }
        .padding(.horizontal, DBSpacing.space20)
    }
    
    private var startButton: some View {
        DBButton(
            model: viewModel.uiState.buttonModel,
            onAction: viewModel.start
        )
        .frame(maxWidth: .infinity)
        .padding(DBSpacing.medium)
        .disabled(viewModel.busy)
    }
}

#Preview {
    WelcomeView(viewModel: WelcomeViewModel(router: AppRouter()))
}
