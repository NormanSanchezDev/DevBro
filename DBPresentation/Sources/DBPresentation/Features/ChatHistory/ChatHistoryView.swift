//
//  ChatHistoryView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

struct ChatHistoryView: View {
    @State private var viewModel: ChatHistoryViewModel

    // MARK: - Initializer
    init(viewModel: ChatHistoryViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBBackground(isAnimated: false) {
            List {
                if viewModel.loaded, viewModel.conversations.isEmpty {
                    DBPlaceholder(model: .init(
                        title: viewModel.query.isEmpty ? viewModel.uiState.empty : viewModel.uiState.noMatches
                    ))
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
                ForEach(viewModel.conversations) { conversation in
                    row(conversation)
                }
            }
            .scrollContentBackground(.hidden)
        }
        .searchable(text: $viewModel.query, prompt: Text(viewModel.uiState.searchPrompt, bundle: .module))
        .navigationTitle(Text(viewModel.uiState.title, bundle: .module))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: viewModel.query) { await viewModel.search() }
    }

    // MARK: - Content
    private func row(_ conversation: Conversation) -> some View {
        Button {
            viewModel.choose(conversation)
        } label: {
            VStack(alignment: .leading, spacing: DBSpacing.space4) {
                DBText(model: .init("\(conversation.title)", type: .headline, isMultiline: true, textAlignment: .leading))
                Text(conversation.updatedAt, format: .dateTime.day().month().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .swipeActions {
            Button(role: .destructive) {
                Task { await viewModel.delete(conversation) }
            } label: {
                Label { Text("chat_delete", bundle: .module) } icon: { Image(systemName: "trash") }
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    NavigationStack {
        ChatHistoryView(viewModel: .init(
            user: .preview,
            session: .preview(root: .main),
            router: MainRouter(),
            assistant: AppDependencies.preview.assistant
        ))
    }
}
#endif
