//
//  SignUpView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

struct SignUpView: View {
    let viewModel: AuthenticationViewModel
    var body: some View { AuthenticationForm(viewModel: viewModel) }
}
