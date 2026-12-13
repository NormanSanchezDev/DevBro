//
//  DNSMailExchangeDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation
import Network

/// Asks the system resolver for the MX records of a domain.
struct DNSMailExchangeDataSource: MailExchangeDataSource {
    var timeout: Duration = .seconds(3)

    func mailExchanges(of domain: String) async -> MailExchangeAnswer {
        let answer = await MailExchangeQuery(domain: domain).run(timeout: timeout)
        guard answer == .missing else { return answer }
        return await isOnline() ? .missing : .failed
    }

    /// Without a network the resolver answers that nothing exists, which must not reject a domain.
    private func isOnline() async -> Bool {
        for await path in NWPathMonitor() {
            return path.status == .satisfied
        }
        return false
    }
}
