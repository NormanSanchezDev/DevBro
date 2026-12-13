//
//  MemoryRanker.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Chooses the memories related to a query over a graph that joins memories with concepts.
///
/// A memory is a seed when its vector is close to the query or the query names one of its
/// concepts. Its neighbours, the memories that share a concept with a seed, are then added.
/// A rare concept links more strongly than a common one.
public struct MemoryRanker: Sendable {
    private let limit: Int
    private let seedCount: Int
    private let minimumSimilarity: Float
    private let mentionWeight: Float
    private let neighbourWeight: Float

    public init(
        limit: Int = 4,
        seedCount: Int = 3,
        minimumSimilarity: Float = 0.6,
        mentionWeight: Float = 1,
        neighbourWeight: Float = 0.8
    ) {
        self.limit = limit
        self.seedCount = seedCount
        self.minimumSimilarity = minimumSimilarity
        self.mentionWeight = mentionWeight
        self.neighbourWeight = neighbourWeight
    }

    public func rank(_ memories: [MemoryItem], query: String, vector: [Float]?) -> [MemoryItem] {
        let rarity = rarity(in: memories)
        let folded = Self.fold(query)
        let scored = memories.map { memory in
            let similarity = Self.cosine(vector, memory.vector)
            let mention = memory.concepts.map(Self.fold)
                .filter { folded.contains($0) }
                .compactMap { rarity[$0] }
                .max() ?? 0
            let related = similarity >= minimumSimilarity || mention > 0
            return (memory: memory, score: related ? similarity + mention * mentionWeight : 0)
        }
        let seeds = scored.filter { $0.score > 0 }
            .sorted { $0.score > $1.score }
            .prefix(seedCount)
        let seedIDs = Set(seeds.map(\.memory.id))
        let seedConcepts = Set(seeds.flatMap { $0.memory.concepts.map(Self.fold) })
        let ranked = scored.map { entry in
            guard !seedIDs.contains(entry.memory.id) else { return entry }
            let link = entry.memory.concepts.map(Self.fold)
                .filter(seedConcepts.contains)
                .compactMap { rarity[$0] }
                .max() ?? 0
            return (memory: entry.memory, score: entry.score + link * neighbourWeight)
        }
        return ranked.filter { $0.score > 0 }
            .sorted { ($0.score, $0.memory.createdAt) > ($1.score, $1.memory.createdAt) }
            .prefix(limit)
            .map(\.memory)
    }

    /// How specific each concept is, from 0 to 1: one that few memories hold weighs more.
    private func rarity(in memories: [MemoryItem]) -> [String: Float] {
        var counts: [String: Int] = [:]
        for memory in memories {
            for concept in Set(memory.concepts.map(Self.fold)) where !concept.isEmpty {
                counts[concept, default: 0] += 1
            }
        }
        let scale = log(1 + Float(memories.count))
        return counts.mapValues { log(1 + Float(memories.count) / Float($0)) / scale }
    }

    static func cosine(_ lhs: [Float]?, _ rhs: [Float]?) -> Float {
        guard let lhs, let rhs, lhs.count == rhs.count else { return 0 }
        var dot: Float = 0, left: Float = 0, right: Float = 0
        for (a, b) in zip(lhs, rhs) {
            dot += a * b
            left += a * a
            right += b * b
        }
        guard left > 0, right > 0 else { return 0 }
        return dot / (left.squareRoot() * right.squareRoot())
    }

    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
