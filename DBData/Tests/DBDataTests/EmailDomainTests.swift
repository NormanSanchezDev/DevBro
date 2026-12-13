//
//  EmailDomainTests.swift
//  DBDataTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Foundation
import Supabase
import Testing
@testable import DBData

private let mailServer = Data([0, 10, 2, 109, 120, 0])
private let nullExchange = Data([0, 0, 0])

@Test(arguments: [
    (MailExchangeAnswer.records([mailServer]), EmailDomainStatus.accepts),
    (.records([nullExchange, mailServer]), .accepts),
    (.records([nullExchange]), .rejects),
    (.records([]), .rejects),
    (.missing, .rejects),
    (.failed, .unknown)
])
func decidesFromTheMailExchangeAnswer(answer: MailExchangeAnswer, status: EmailDomainStatus) async {
    let repository = EmailDomainRepositoryImpl(source: FixedSource(answer: answer))
    #expect(await repository.status(of: "example.com") == status)
}

@Test func systemResolverAlwaysAnswersInTime() async {
    let source = DNSMailExchangeDataSource(timeout: .seconds(2))
    let answer = await source.mailExchanges(of: "devbro.invalid")
    #expect(answer == .missing || answer == .failed)
}

@Test(arguments: [ErrorCode.emailExists, .userAlreadyExists])
func mapsATakenEmail(code: ErrorCode) {
    let error = AuthError.api(
        message: "taken",
        errorCode: code,
        underlyingData: Data(),
        underlyingResponse: HTTPURLResponse()
    )
    #expect(AuthenticationRepositoryImpl.map(error) as? AuthenticationError == .emailTaken)
}

private struct FixedSource: MailExchangeDataSource {
    let answer: MailExchangeAnswer
    func mailExchanges(of domain: String) async -> MailExchangeAnswer { answer }
}
