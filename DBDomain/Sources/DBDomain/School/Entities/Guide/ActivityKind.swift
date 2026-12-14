//
//  ActivityKind.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// What an activity asks the person to do.
public enum ActivityKind: String, Hashable, Sendable, Decodable, CaseIterable {
    case arrange
    case complete
    case predict
    case decide
    case fix
}
