//
//  EmailDomainStatus.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

/// Whether a domain can receive email.
public enum EmailDomainStatus: Equatable, Sendable {
    case accepts
    case rejects
    /// The question could not be answered, for example without a network.
    case unknown
}
