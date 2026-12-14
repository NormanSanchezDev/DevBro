//
//  ConversationContext.swift
//  DBCore
//
//  Created by Norman Sánchez on 13/12/26.
//

/// What came before a message: the recent turns of the conversation, the summary of the
/// older ones, the excerpts of them that relate to the message and facts remembered from
/// other conversations.
///
/// ## Example
///
/// ```swift
/// let context = ConversationContext(
///     turns: [
///         .init(speaker: .user, text: "What is an actor?"),
///         .init(speaker: .assistant, text: "A reference type that protects its state.")
///     ],
///     summary: "The person is learning Swift concurrency.",
///     memories: ["Prefers examples in Swift."]
/// )
/// ```
public struct ConversationContext: Sendable, Equatable {
    /// One earlier message.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let turn = ConversationContext.Turn(speaker: .user, text: "Show me an example.")
    /// ```
    public struct Turn: Sendable, Equatable {
        /// Who wrote a turn.
        ///
        /// ## Example
        ///
        /// ```swift
        /// let speaker = ConversationContext.Turn.Speaker.assistant
        /// ```
        public enum Speaker: Sendable, Equatable {
            /// The person.
            case user
            /// DevBro.
            case assistant
        }

        /// Who wrote the message.
        public let speaker: Speaker
        /// The message.
        public let text: String

        /// Creates a turn.
        ///
        /// - Parameters:
        ///   - speaker: Who wrote the message.
        ///   - text: The message.
        public init(speaker: Speaker, text: String) {
            self.speaker = speaker
            self.text = text
        }
    }

    /// The recent turns, the oldest first.
    public let turns: [Turn]
    /// The condensed older part of the conversation.
    public let summary: String?
    /// Older exchanges of this conversation that relate to the message, the oldest first.
    public let excerpts: [String]
    /// Facts about the person, the most relevant first.
    public let memories: [String]

    /// Creates a context.
    ///
    /// - Parameters:
    ///   - turns: The recent turns, the oldest first.
    ///   - summary: The condensed older part, if any.
    ///   - excerpts: Older exchanges related to the message.
    ///   - memories: Facts from other conversations, the most relevant first.
    public init(
        turns: [Turn] = [], summary: String? = nil, excerpts: [String] = [], memories: [String] = []
    ) {
        self.turns = turns
        self.summary = summary
        self.excerpts = excerpts
        self.memories = memories
    }
}
