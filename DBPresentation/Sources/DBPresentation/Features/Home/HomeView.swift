//
//  HomeView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI
import DBDesignSystem

public struct HomeView: View {
    
    @State
    var viewModel: HomeViewModel
    
    public init(viewModel: HomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    public var body: some View {
        DBChildView(header: viewModel.uiState.header) {
            
        }
    }
}

#if DEBUG
#Preview {
    HomeView(viewModel: .init(router: AppRouter()))
}
#endif
