//
//  QuestionBankRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Provides the reviewed questions. Invalid questions are left out of the bank.
public protocol QuestionBankRepository: Sendable {
    func bank(language: String) async throws -> QuestionBank
}
