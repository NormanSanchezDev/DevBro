//
//  MailExchangeDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// The answer to an MX query.
enum MailExchangeAnswer: Equatable, Sendable {
    /// The raw data of every MX record: a two byte preference followed by the server name.
    case records([Data])
    /// The domain does not exist or has no MX record.
    case missing
    /// The query could not be answered.
    case failed
}

protocol MailExchangeDataSource: Sendable {
    func mailExchanges(of domain: String) async -> MailExchangeAnswer
}
