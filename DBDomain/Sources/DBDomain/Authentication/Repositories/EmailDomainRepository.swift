//
//  EmailDomainRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

/// Looks up whether a domain has mail servers.
public protocol EmailDomainRepository: Sendable {
    func status(of domain: String) async -> EmailDomainStatus
}
