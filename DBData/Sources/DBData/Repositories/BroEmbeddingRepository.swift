//
//  BroEmbeddingRepository.swift
//  DBData
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBCore
import DBDomain

/// Adapts the on-device embedder to the domain.
public struct BroEmbeddingRepository: TextEmbeddingRepository {
    private let embedder: TextEmbedder

    public init(embedder: TextEmbedder = TextEmbedder()) { self.embedder = embedder }

    public func vector(for text: String) async -> [Float]? {
        await embedder.vector(for: text)
    }
}
