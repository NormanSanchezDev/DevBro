//
//  EmailConfirmationView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

struct EmailConfirmationView: View {
    @State var viewModel: EmailConfirmationViewModel

    var body: some View {
        DBFlowPage(
            header: .init(
                title: "auth_confirmation_title",
                subtitle: "auth_confirmation_summary",
                bundle: .module
            )
        ) {
            if let email = viewModel.email {
                DBText(
                    model: .init(
                        LocalizedStringKey(email),
                        isMultiline: true
                    )
                )
            }
        } actions: {
            DBFlowFeedback(
                model: .init(
                    message: viewModel.feedback,
                    busy: viewModel.busy
                )
            )
            
            DBButton(
                model: .init(
                    title: "auth_resend",
                    bundle: .module
                )
            ) {
                Task { await viewModel.resendLink() }
            }
            .disabled(viewModel.email == nil || viewModel.busy)
            
            DBButton(
                model: .init(
                    title: "auth_sign_in",
                    type: .tertiary,
                    bundle: .module),
                onAction: viewModel.signIn
            )
            .disabled(viewModel.busy)
            
            DBButton(
                model: .init(
                    title: "auth_back_to_welcome",
                    type: .tertiary,
                    bundle: .module
                )
            ) {
                Task { await viewModel.restart() }
            }
            .disabled(viewModel.busy)
        }
    }
}
