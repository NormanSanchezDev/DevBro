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

    public init(viewModel: WelcomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    public var body: some View {
        DBBackground {
            ViewThatFits(in: .vertical) {
                welcomeContent
                ScrollView {
                    welcomeContent
                }
            }
            
        }.safeAreaInset(edge: .bottom, content: {
            DBButton(model: viewModel.uiState.buttonModel, onAction: viewModel.start)
        })
    }

    private var welcomeContent: some View {
        VStack(alignment: .leading) {
            DBImage(model: viewModel.uiState.imageModel)
                .frame(maxWidth: .infinity, maxHeight: 200)
            DBHeaderView(model: viewModel.uiState.headerModel)
            DBPlaceholder(model: viewModel.uiState.disclaimerAI)
                .frame(maxWidth: .infinity)
                .padding(.top, DBSpacing.space16)
        }
        .padding(.horizontal, 20)
    }
}

#Preview {
    WelcomeView(viewModel: WelcomeViewModel(router: AppRouter()))
}
