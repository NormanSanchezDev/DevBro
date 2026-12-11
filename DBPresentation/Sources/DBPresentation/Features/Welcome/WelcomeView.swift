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
            VStack(alignment: .leading) {
                DBImage(model: viewModel.uiState.imageModel)
                    .frame(maxWidth: .infinity, maxHeight: 200)
                DBHeaderView(model: viewModel.uiState.headerModel)
            }
            .padding(.horizontal, 20)
            
        }.safeAreaInset(edge: .bottom, content: {
            DBButton(model: viewModel.uiState.buttonModel, onAction: viewModel.start)
        })
    }
}

#Preview {
    WelcomeView(viewModel: WelcomeViewModel(router: AppRouter()))
}
