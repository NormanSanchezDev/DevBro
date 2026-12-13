//
//  TextEmbeddingRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// Turns text into a vector whose direction carries its meaning.
public protocol TextEmbeddingRepository: Sendable {
    /// The vector of the text, or `nil` when the device cannot compute it.
    func vector(for text: String) async -> [Float]?
}
