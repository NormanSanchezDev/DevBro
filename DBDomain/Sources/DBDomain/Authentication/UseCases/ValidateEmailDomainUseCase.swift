//
//  ValidateEmailDomainUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

/// Asks whether the domain of a well formed email address can receive mail.
public struct ValidateEmailDomainUseCase: Sendable {
    private let repository: any EmailDomainRepository

    public init(repository: any EmailDomainRepository) {
        self.repository = repository
    }

    public func execute(email: String) async -> EmailDomainStatus {
        guard let domain = EmailAddressRule.domain(of: email) else { return .unknown }
        return await repository.status(of: domain)
    }
}
