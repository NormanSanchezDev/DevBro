//
//  MainContainerView 2.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

public struct MainContainerView: View {
    @State var viewModel: MainContainerViewModel
    
    public init(viewModel: MainContainerViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        DBFlowPage(
            header: .init(
                title: "main_title",
                subtitle: "main_summary",
                bundle: .module
            )
        ) {
            if let name = viewModel.user.displayName ?? viewModel.user.email {
                DBText(
                    model: .init(
                        LocalizedStringKey(name),
                        isMultiline: true
                    )
                )
            }
            if let recommendation = viewModel.learningLevel {
                DBText(
                    model: .init(
                        recommendation,
                        isMultiline: true,
                        bundle: .module
                    )
                )
            }
            DBFlowFeedback(
                model: .init(
                    message: viewModel.feedback,
                    busy: viewModel.busy
                )
            )
            DBButton(
                model: .init(
                    title: "auth_sign_out",
                    type: .tertiary,
                    bundle: .module
                )
            ) {
                Task { await viewModel.leave() }
            }
            .disabled(viewModel.busy)
        }
        .task { await viewModel.load() }
    }
}
