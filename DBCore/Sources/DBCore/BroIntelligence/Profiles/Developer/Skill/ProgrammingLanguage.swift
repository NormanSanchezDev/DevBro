//
//  ProgrammingLanguage.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

@Generable
public enum ProgrammingLanguage: String, CaseIterable, Sendable {
    case swift = "Swift"
    case kotlin = "Kotlin"
    case java = "Java"
    case python = "Python"
    case php = "PHP"
    case c = "C"
    case javascript = "JavaScript"
    case other = "Other"

    public var displayName: String {
        rawValue
    }
}
