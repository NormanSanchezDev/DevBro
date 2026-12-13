//
//  AssistantUseCases.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain

public struct AssistantUseCases: Sendable {
    let list: ListConversationsUseCase
    let load: LoadMessagesUseCase
    let delete: DeleteConversationUseCase
    let search: SearchConversationsUseCase
    let send: SendMessageUseCase
    let remember: RememberExchangeUseCase
    let compact: CompactConversationUseCase
    let forget: ForgetMemoriesUseCase

    /// Wires every assistant use case from its repositories.
    public init(
        conversations: any ConversationRepository,
        memory: any MemoryRepository,
        assistant: any ChatAssistantRepository,
        embedding: any TextEmbeddingRepository
    ) {
        list = .init(repository: conversations)
        load = .init(repository: conversations)
        delete = .init(repository: conversations)
        search = .init(conversations: conversations, memory: memory, embedding: embedding)
        send = .init(conversations: conversations, memory: memory, assistant: assistant, embedding: embedding)
        remember = .init(memory: memory, assistant: assistant, embedding: embedding)
        compact = .init(conversations: conversations, assistant: assistant)
        forget = .init(repository: memory)
    }
}
