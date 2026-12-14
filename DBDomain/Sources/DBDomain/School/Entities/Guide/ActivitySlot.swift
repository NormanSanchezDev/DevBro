//
//  ActivitySlot.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A named gap of a code template and the block that belongs in it.
public struct ActivitySlot: Hashable, Sendable, Decodable, Identifiable {
    public let id: String
    public let label: String
    public let answerID: String
    /// What to think about when the block placed here is wrong.
    public let feedback: String

    public init(id: String, label: String, answerID: String, feedback: String) {
        self.id = id
        self.label = label
        self.answerID = answerID
        self.feedback = feedback
    }
}
