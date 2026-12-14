//
//  DBArrangeSlot.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A named gap of a ``DBArrangeBoard`` and what has been placed in it.
///
/// ## Example
///
/// ```swift
/// let slot = DBArrangeSlot(id: "condition", label: "Condition", blockID: "less", text: "i < 5")
/// ```
public struct DBArrangeSlot: Identifiable, Hashable, Sendable {
    public let id: String
    /// What goes in the gap. It is shown as is, without localization.
    public let label: String
    let blockID: String?
    let text: String?
    let outcome: DBAnswerOutcome?

    /// Creates a slot.
    ///
    /// - Parameters:
    ///   - id: The identifier reported by the board.
    ///   - label: The visible name of the gap.
    ///   - blockID: The identifier of the placed block, if any.
    ///   - text: The code of the placed block, if any.
    ///   - outcome: The correction of the slot. `nil` while it has not been checked.
    public init(
        id: String,
        label: String,
        blockID: String? = nil,
        text: String? = nil,
        outcome: DBAnswerOutcome? = nil
    ) {
        self.id = id
        self.label = label
        self.blockID = blockID
        self.text = text
        self.outcome = outcome
    }
}
