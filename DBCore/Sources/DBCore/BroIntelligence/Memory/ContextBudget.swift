//
//  ContextBudget.swift
//  DBCore
//
//  Created by Norman Sánchez on 13/12/26.
//

/// Splits the model's window between the response, the instructions and the conversation.
///
/// A quarter is reserved for the response and an eighth for instructions and tools. Of the
/// rest, memories, excerpts and summary get bounded shares and the recent turns take what
/// is left, the newest first. A text that is too long is shortened, not dropped.
struct ContextBudget: Sendable {
    /// Below this a shortened text says too little to be worth its tokens.
    private static let smallestClip = 32

    let contextSize: Int
    let count: @Sendable (String) async -> Int

    /// The most tokens a response may use, so it never pushes the request out of the window.
    var responseTokens: Int { contextSize / 4 }

    func fit(_ context: ConversationContext, prompt: String) async -> ConversationContext {
        var available = max(0, contextSize - responseTokens - contextSize / 8 - (await count(prompt)))

        let memories = await whole(context.memories, share: available / 5)
        available -= memories.cost
        let excerpts = await whole(context.excerpts, share: available / 4)
        available -= excerpts.cost

        var summary: String?
        if let candidate = context.summary, let fitted = await clip(candidate, to: available / 3) {
            summary = fitted.text
            available -= fitted.cost
        }

        let turnLimit = available * 2 / 3
        var turns: [ConversationContext.Turn] = []
        for turn in context.turns.reversed() {
            guard let fitted = await clip(turn.text, to: min(turnLimit, available)) else { break }
            available -= fitted.cost
            turns.append(.init(speaker: turn.speaker, text: fitted.text))
        }
        return ConversationContext(
            turns: turns.reversed(), summary: summary, excerpts: excerpts.texts, memories: memories.texts
        )
    }

    /// The texts that fit complete in a share, in their order of relevance.
    private func whole(_ texts: [String], share: Int) async -> (texts: [String], cost: Int) {
        var kept: [String] = []
        var spent = 0
        for text in texts {
            let cost = await count(text)
            guard spent + cost <= share else { continue }
            spent += cost
            kept.append(text)
        }
        return (kept, spent)
    }

    private func clip(_ text: String, to limit: Int) async -> (text: String, cost: Int)? {
        let cost = await count(text)
        if cost <= limit { return (text, cost) }
        guard limit >= Self.smallestClip else { return nil }
        let shortened = String(text.prefix(text.count * limit / cost * 9 / 10)) + "…"
        let shortenedCost = await count(shortened)
        return shortenedCost <= limit ? (shortened, shortenedCost) : nil
    }
}
