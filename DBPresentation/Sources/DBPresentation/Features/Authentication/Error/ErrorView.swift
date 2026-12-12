//
//  ErrorView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

struct ErrorView: View {
    let viewModel: ErrorViewModel

    var body: some View {
        DBFlowPage(
            header: .init(
                title: "auth_error_title",
                subtitle: viewModel.message.text,
                bundle: .module
            )
        ) {
        } actions: {
            DBButton(
                model: .init(
                    title: "flow_retry",
                    bundle: .module
                ),
                onAction: viewModel.retry
            )
        }
    }
}
