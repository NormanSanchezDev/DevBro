//
//  ChatView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

struct ChatView: View {
    @State private var viewModel: ChatViewModel
    @State private var position = ScrollPosition(edge: .bottom)

    // MARK: - Initializer
    init(viewModel: ChatViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBBackground(isAnimated: false) {
            ScrollView {
                VStack(spacing: DBSpacing.space12) {
                    transcript
                }
                .padding(DBSpacing.medium)
            }
            .scrollPosition($position)
            .defaultScrollAnchor(.bottom, for: .sizeChanges)
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaInset(edge: .bottom) {
            DBChatComposer(model: viewModel.uiState.composer, text: $viewModel.draft, isSending: viewModel.sending) {
                Task { await viewModel.send() }
            }
        }
        .navigationTitle(Text("chat_title", bundle: .module))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
        .dbPopup(viewModel.asksToResume ? viewModel.uiState.resumePopup : nil) {
            viewModel.openHistory()
        } onCancel: {
            viewModel.startNew()
        }
        .onChange(of: viewModel.messages.last?.id) { position.scrollTo(edge: .bottom) }
        .onChange(of: viewModel.pendingQuestion) { position.scrollTo(edge: .bottom) }
        .task(id: viewModel.visit) { await viewModel.appear() }
        .onChange(of: viewModel.chosenConversation) { _, chosen in
            guard chosen != nil else { return }
            Task { await viewModel.resumeChosen() }
        }
    }

    // MARK: - Content
    @ViewBuilder
    private var transcript: some View {
        if viewModel.isEmpty {
            DBPlaceholder(model: viewModel.uiState.placeholder)
        }
        ForEach(viewModel.messages) { message in
            DBChatBubble(text: message.text, role: message.role == .user ? .user : .assistant)
        }
        if let question = viewModel.pendingQuestion {
            DBChatBubble(text: question, role: .user)
            DBChatTypingIndicator()
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                viewModel.leave()
            } label: {
                Label { Text("chat_back", bundle: .module) } icon: { Image(systemName: "chevron.backward") }
            }
            .accessibilityIdentifier("chat_back")
        }
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                viewModel.openHistory()
            } label: {
                Label { Text("chat_history_title", bundle: .module) } icon: { Image(systemName: "clock.arrow.circlepath") }
            }
            .accessibilityIdentifier("chat_history")
            Button {
                viewModel.startNew()
            } label: {
                Label { Text("chat_new", bundle: .module) } icon: { Image(systemName: "square.and.pencil") }
            }
            .accessibilityIdentifier("chat_new")
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    NavigationStack {
        ChatView(viewModel: .init(
            user: .preview,
            session: .preview(root: .main),
            router: MainRouter(),
            assistant: AppDependencies.preview.assistant
        ))
    }
}
#endif
