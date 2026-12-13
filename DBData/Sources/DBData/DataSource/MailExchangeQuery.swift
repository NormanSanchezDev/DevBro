//
//  MailExchangeQuery.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import dnssd
import Foundation

/// One `DNSServiceQueryRecord` call. All its state lives on its serial queue.
final class MailExchangeQuery: @unchecked Sendable {
    private let domain: String
    private let queue = DispatchQueue(label: "com.devbro.mail-exchange")
    private var service: DNSServiceRef?
    private var records: [Data] = []
    private var continuation: CheckedContinuation<MailExchangeAnswer, Never>?

    init(domain: String) {
        self.domain = domain
    }

    func run(timeout: Duration) async -> MailExchangeAnswer {
        await withCheckedContinuation { continuation in
            queue.async {
                self.continuation = continuation
                self.start()
                self.queue.asyncAfter(deadline: .now() + timeout / .seconds(1)) {
                    self.finish(.failed)
                }
            }
        }
    }

    private func start() {
        let status = DNSServiceQueryRecord(
            &service,
            kDNSServiceFlagsReturnIntermediates,
            0,
            domain,
            UInt16(kDNSServiceType_MX),
            UInt16(kDNSServiceClass_IN),
            { _, flags, _, error, _, type, _, length, data, _, context in
                guard let context else { return }
                let query = Unmanaged<MailExchangeQuery>.fromOpaque(context).takeUnretainedValue()
                let record = data.map { Data(bytes: $0, count: Int(length)) }
                query.receive(record, type: Int(type), flags: flags, error: Int(error))
            },
            Unmanaged.passUnretained(self).toOpaque()
        )
        guard status == kDNSServiceErr_NoError, let service,
              DNSServiceSetDispatchQueue(service, queue) == kDNSServiceErr_NoError else {
            finish(.failed)
            return
        }
    }

    private func receive(_ record: Data?, type: Int, flags: DNSServiceFlags, error: Int) {
        if error == kDNSServiceErr_NoSuchRecord || error == kDNSServiceErr_NoSuchName {
            finish(.missing)
        } else if error != kDNSServiceErr_NoError {
            finish(.failed)
        } else if type == kDNSServiceType_MX, let record {
            records.append(record)
            if flags & kDNSServiceFlagsMoreComing == 0 { finish(.records(records)) }
        }
    }

    private func finish(_ answer: MailExchangeAnswer) {
        guard let continuation else { return }
        self.continuation = nil
        if let service { DNSServiceRefDeallocate(service) }
        service = nil
        continuation.resume(returning: answer)
    }
}
