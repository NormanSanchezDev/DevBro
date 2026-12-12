//
//  QuestionDifficulty.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// How much evidence of proficiency a question provides.
public enum QuestionDifficulty: Int, Codable, Sendable, CaseIterable, Comparable {
    case introductory = 1
    case intermediate = 2
    case advanced = 3

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    /// The next level up, staying at ``advanced`` when there is none.
    var harder: Self { Self(rawValue: rawValue + 1) ?? self }

    /// The next level down, staying at ``introductory`` when there is none.
    var easier: Self { Self(rawValue: rawValue - 1) ?? self }
}
