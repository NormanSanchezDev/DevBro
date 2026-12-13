//
//  MemoryExtraction.swift
//  DBCore
//
//  Created by Norman Sánchez on 13/12/26.
//

import FoundationModels

/// What is worth remembering from one exchange with DevBro.
///
/// ## Example
///
/// ```swift
/// let memory = try await intelligence.extractMemory(
///     question: "How do I protect shared state?",
///     answer: "Use an actor."
/// )
/// print(memory.fact, memory.concepts)
/// ```
@Generable
public struct MemoryExtraction: Sendable, Equatable {
    /// One sentence about what the person asked, is learning or prefers.
    @Guide(description: "One short sentence with what the person asked about, is learning or prefers. Same language as the person.")
    public var fact: String
    /// Short technical topics that link this memory with others.
    @Guide(description: "Up to five short technical topics, lowercase, such as concurrency, actors or swiftui.")
    public var concepts: [String]

    /// Creates a memory.
    ///
    /// - Parameters:
    ///   - fact: The sentence to remember.
    ///   - concepts: The topics that link it with other memories.
    public init(fact: String, concepts: [String]) {
        self.fact = fact
        self.concepts = concepts
    }
}
