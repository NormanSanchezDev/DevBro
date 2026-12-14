//
//  ActivityOption.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One answer of a choice, with the reason it is right or wrong.
public struct ActivityOption: Hashable, Sendable, Decodable, Identifiable {
    public let id: String
    public let text: String
    public let feedback: String

    public init(id: String, text: String, feedback: String) {
        self.id = id
        self.text = text
        self.feedback = feedback
    }
}
