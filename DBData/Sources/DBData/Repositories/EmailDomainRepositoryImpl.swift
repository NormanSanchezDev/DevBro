//
//  EmailDomainRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Foundation

/// Decides whether a domain receives mail from its MX records.
public struct EmailDomainRepositoryImpl: EmailDomainRepository {
    private static let nullExchangeLength = 3

    private let source: any MailExchangeDataSource

    public init() {
        source = DNSMailExchangeDataSource()
    }

    init(source: any MailExchangeDataSource) {
        self.source = source
    }

    public func status(of domain: String) async -> EmailDomainStatus {
        switch await source.mailExchanges(of: domain) {
        case .records(let records):
            records.contains { $0.count > Self.nullExchangeLength } ? .accepts : .rejects
        case .missing:
            .rejects
        case .failed:
            .unknown
        }
    }
}
