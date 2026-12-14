//
//  ConversationRecall.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Picks the exchanges already folded into the summary that relate to a new message, so a
/// resumed conversation recovers their detail without sending the whole history.
///
/// A memory points to its exchange through the date of the answer it was taken from.
struct ConversationRecall: Sendable {
    private static let questionLength = 300
    private static let answerLength = 900
    private static let dateTolerance: TimeInterval = 0.0005

    private let ranker = MemoryRanker(limit: 2)

    func excerpts(
        for query: String, vector: [Float]?, memories: [MemoryItem], older: [ChatMessage]
    ) -> [String] {
        let answered = memories.filter { index(of: $0, in: older) != nil }
        return ranker.rank(answered, query: query, vector: vector)
            .compactMap { index(of: $0, in: older) }
            .sorted()
            .map { index in
                """
                Person: \(older[index - 1].text.prefix(Self.questionLength))
                DevBro: \(older[index].text.prefix(Self.answerLength))
                """
            }
    }

    /// The position of the answer a memory came from, when its question precedes it.
    private func index(of memory: MemoryItem, in messages: [ChatMessage]) -> Int? {
        messages.indices.dropFirst().first { index in
            messages[index].role == .assistant
                && abs(messages[index].createdAt.timeIntervalSince(memory.createdAt)) < Self.dateTolerance
        }
    }
}
