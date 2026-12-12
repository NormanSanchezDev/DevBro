//
//  ProgrammingLanguage.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// A programming language that a request or a code example targets.
///
/// ## Example
///
/// ```swift
/// let language = ProgrammingLanguage.javascript
/// language.displayName
/// ```
@Generable
public enum ProgrammingLanguage: String, CaseIterable, Sendable {
    /// Swift.
    case swift = "Swift"
    /// Kotlin.
    case kotlin = "Kotlin"
    /// Java.
    case java = "Java"
    /// Python.
    case python = "Python"
    /// PHP.
    case php = "PHP"
    /// C.
    case c = "C"
    /// JavaScript.
    case javascript = "JavaScript"
    /// A language outside this list. The session instructions then name none.
    case other = "Other"

    /// The name shown to people and written into prompts.
    public var displayName: String {
        rawValue
    }
}
