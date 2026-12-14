//
//  SchoolView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import SwiftUI

struct SchoolView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: SchoolViewModel

    // MARK: - Initializer
    init(viewModel: SchoolViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView(header: viewModel.uiState.header) {
            ForEach(viewModel.uiState.cards) { card in
                DBComplexCard(model: card.model) { _ in
                    viewModel.open(card)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button {
                    dismiss()
                } label: {
                    Label {
                        Text("school.close", bundle: .module)
                    } icon: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    NavigationStack {
        SchoolView(viewModel: .init(router: SchoolRouter()))
    }
}
#endif
