//
//  PasswordRequirement.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

/// A rule that a new password has to meet.
public enum PasswordRequirement: CaseIterable, Sendable {
    case minimumLength
    case uppercase
    case number
    case specialCharacter

    private static let requiredCharacters = 8

    public func isSatisfied(by password: String) -> Bool {
        switch self {
        case .minimumLength: password.count >= Self.requiredCharacters
        case .uppercase: password.contains(where: \.isUppercase)
        case .number: password.contains(where: \.isNumber)
        case .specialCharacter: password.contains { !$0.isLetter && !$0.isNumber && !$0.isWhitespace }
        }
    }

    /// Whether the password meets every rule.
    public static func allSatisfied(by password: String) -> Bool {
        allCases.allSatisfy { $0.isSatisfied(by: password) }
    }
}
