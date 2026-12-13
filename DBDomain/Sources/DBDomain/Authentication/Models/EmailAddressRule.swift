//
//  EmailAddressRule.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Checks the shape of an email address before asking anyone whether it exists.
public enum EmailAddressRule {
    private static let minimumLength = 5

    /// Returns the first problem of the address, or `nil` when its shape is valid.
    public static func issue(in email: String) -> EmailAddressIssue? {
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if email.isEmpty { return .empty }
        guard let at = email.firstIndex(of: "@") else { return .missingAt }
        if !email[email.index(after: at)...].contains(".") { return .missingDot }
        if email.count < minimumLength { return .tooShort }
        return matchesFormat(email) ? nil : .invalidFormat
    }

    /// The lowercased text after the `@` of a valid address.
    public static func domain(of email: String) -> String? {
        guard issue(in: email) == nil else { return nil }
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return email.split(separator: "@").last.map { $0.lowercased() }
    }

    private static func matchesFormat(_ email: String) -> Bool {
        let format = #/[A-Za-z0-9_%+\-'!#$&*=?^{|}~\/]+(\.[A-Za-z0-9_%+\-'!#$&*=?^{|}~\/]+)*@([A-Za-z0-9]([A-Za-z0-9\-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}/#
        return email.wholeMatch(of: format) != nil
    }
}
