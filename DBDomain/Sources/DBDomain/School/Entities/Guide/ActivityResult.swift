//
//  ActivityResult.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The correction of an activity and the reason behind it.
public struct ActivityResult: Hashable, Sendable {
    public let isCorrect: Bool
    public let feedback: String
    public let wrongSlotIDs: Set<String>

    public init(isCorrect: Bool, feedback: String, wrongSlotIDs: Set<String> = []) {
        self.isCorrect = isCorrect
        self.feedback = feedback
        self.wrongSlotIDs = wrongSlotIDs
    }
}
