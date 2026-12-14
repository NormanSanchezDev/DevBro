//
//  MemoryRanker.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Chooses the memories related to a query over a graph that joins memories with concepts.
///
/// A memory is a seed when the query names one of its concepts, or when its vector is close
/// to the query. Sentence vectors of unrelated texts are already close, so with enough
/// memories a similarity counts only if it also stands out from the rest.
///
/// The neighbours of a seed, the memories that share a concept with it, are then added.
/// A rare concept links more strongly than a common one.
public struct MemoryRanker: Sendable {
    private let limit: Int
    private let seedCount: Int
    private let minimumSimilarity: Float
    private let smallSetSimilarity: Float
    private let smallSet = 5
    private let mentionWeight: Float
    private let neighbourWeight: Float

    public init(
        limit: Int = 4,
        seedCount: Int = 3,
        minimumSimilarity: Float = 0.8,
        smallSetSimilarity: Float = 0.9,
        mentionWeight: Float = 1,
        neighbourWeight: Float = 0.8
    ) {
        self.limit = limit
        self.seedCount = seedCount
        self.minimumSimilarity = minimumSimilarity
        self.smallSetSimilarity = smallSetSimilarity
        self.mentionWeight = mentionWeight
        self.neighbourWeight = neighbourWeight
    }

    public func rank(_ memories: [MemoryItem], query: String, vector: [Float]?) -> [MemoryItem] {
        let rarity = rarity(in: memories)
        let words = Self.words(query)
        let isClose = closeness(of: memories.map { Self.cosine(vector, $0.vector) })
        let scored = memories.map { memory in
            let similarity = Self.cosine(vector, memory.vector)
            let mention = memory.concepts
                .filter { Self.names($0, in: words) }
                .map(Self.fold)
                .compactMap { rarity[$0] }
                .max() ?? 0
            let related = isClose(similarity) || mention > 0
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

    /// Whether a similarity is high enough, given all the similarities to the query.
    private func closeness(of similarities: [Float]) -> (Float) -> Bool {
        let known = similarities.filter { $0 > 0 }
        guard known.count >= smallSet else {
            return { [smallSetSimilarity] in $0 >= smallSetSimilarity }
        }
        let mean = known.reduce(0, +) / Float(known.count)
        let variance = known.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / Float(known.count)
        let outstanding = mean + variance.squareRoot()
        return { [minimumSimilarity] in $0 >= minimumSimilarity && $0 > outstanding }
    }

    /// Whether the words of a query name every word of a concept, allowing plurals.
    private static func names(_ concept: String, in query: [String]) -> Bool {
        let parts = words(concept)
        return !parts.isEmpty && parts.allSatisfy { part in
            query.contains { word in
                word == part || (min(word.count, part.count) >= 4 && abs(word.count - part.count) <= 2
                    && (word.hasPrefix(part) || part.hasPrefix(word)))
            }
        }
    }

    private static func words(_ text: String) -> [String] {
        fold(text).split { !$0.isLetter && !$0.isNumber }.map(String.init)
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
