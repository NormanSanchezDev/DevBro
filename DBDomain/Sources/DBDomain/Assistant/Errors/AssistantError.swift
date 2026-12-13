//
//  AssistantError.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// Why the assistant could not answer.
public enum AssistantError: Error, Sendable, Equatable {
    public enum Unavailability: Sendable, Equatable {
        case deviceNotEligible
        case notEnabled
        case notReady
    }

    case unavailable(Unavailability)
    case failed
}
