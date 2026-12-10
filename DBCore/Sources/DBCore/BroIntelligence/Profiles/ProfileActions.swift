//
//  ProfileActions.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

public enum ProfileActions: String, CaseIterable, Sendable {
    case edit
    case create
    case update
    case think
    case brainstorm
    case recognize

    public var instruction: String {
        switch self {
        case .edit:
            """
            Review and improve existing code.
            Preserve its intended behavior.
            Explain meaningful changes.
            """

        case .create:
            """
            Create new implementations based on user requirements.
            Prefer maintainable, readable, and idiomatic code.
            """

        case .update:
            """
            Modify existing implementations.
            Preserve compatibility whenever possible.
            Avoid unrelated changes.
            """

        case .think:
            """
            Analyze the problem before proposing a solution.
            Explain technical trade-offs and limitations.
            """

        case .brainstorm:
            """
            Explore multiple possible solutions.
            Compare their advantages and disadvantages.
            Encourage creative technical thinking.
            """

        case .recognize:
            """
            Identify programming languages, frameworks,
            architectural patterns, and relevant code structures.
            Avoid unsupported assumptions.
            """
        }
    }
}
