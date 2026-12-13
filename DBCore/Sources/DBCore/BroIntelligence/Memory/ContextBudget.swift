//
//  ContextBudget.swift
//  DBCore
//
//  Created by Norman Sánchez on 13/12/26.
//

/// Trims a conversation context to what the model's window can hold, keeping room for the
/// instructions and the response. Memories and summary get a bounded share; the recent
/// turns take the rest, the newest first.
struct ContextBudget: Sendable {
    let contextSize: Int
    let count: @Sendable (String) async -> Int

    func fit(_ context: ConversationContext, prompt: String) async -> ConversationContext {
        let reserved = contextSize / 4 + contextSize / 8
        var available = max(0, contextSize - reserved - (await count(prompt)))

        var memories: [String] = []
        var share = available / 5
        for memory in context.memories {
            let cost = await count(memory)
            guard cost <= share else { break }
            share -= cost
            available -= cost
            memories.append(memory)
        }

        var summary: String?
        if let candidate = context.summary {
            let cost = await count(candidate)
            if cost <= available / 3 {
                summary = candidate
                available -= cost
            }
        }

        var turns: [ConversationContext.Turn] = []
        for turn in context.turns.reversed() {
            let cost = await count(turn.text)
            guard cost <= available else { break }
            available -= cost
            turns.append(turn)
        }
        return ConversationContext(turns: turns.reversed(), summary: summary, memories: memories)
    }
}
