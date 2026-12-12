//
//  SeniorityAssignedView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

struct SeniorityAssignedView: View {
    @State var viewModel: OnboardingPageViewModel
    
    init(viewModel: OnboardingPageViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        OnboardingPage(viewModel: viewModel) {
            EmptyView()
        }
    }
}
