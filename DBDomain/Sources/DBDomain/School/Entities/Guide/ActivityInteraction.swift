//
//  ActivityInteraction.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// How an activity is answered, with its verified solution.
public enum ActivityInteraction: Hashable, Sendable {
    case choice(options: [ActivityOption], correctID: String)
    /// Blocks are placed in the slots of a template, written as `{slotID}`.
    case arrange(template: String, slots: [ActivitySlot], blocks: [ExercisePiece])
}
