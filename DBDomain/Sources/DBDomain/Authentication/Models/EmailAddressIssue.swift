//
//  EmailAddressIssue.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

/// The first problem found in an email address typed by a person.
public enum EmailAddressIssue: Equatable, Sendable {
    case empty
    case missingAt
    case missingDot
    case tooShort
    case invalidFormat
}
