//
//  ProfileActions.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// An operation shared by software engineering and design profiles.
///
/// ## Example
///
/// ```swift
/// let route = IntelligenceRequest.Route(specialist: .designer, action: .brainstorm)
/// route.action.instruction
/// ```
@Generable
public enum ProfileActions: String, CaseIterable, Sendable {
    /// Review supplied work and suggest improvements.
    case edit
    /// Create a deliverable from requirements.
    case create
    /// Apply requested changes to existing work.
    case update
    /// Analyze a problem and explain its trade-offs.
    case think
    /// Explore and compare possible approaches.
    case brainstorm
    /// Identify relevant elements and patterns in the supplied material.
    case recognize

    /// Guidance for carrying out the operation in the selected specialty.
    public var instruction: String {
        switch self {
        case .edit:
            """
            Review the supplied work and suggest improvements.
            Preserve its intended behavior.
            Explain meaningful changes.
            """

        case .create:
            """
            Create something that meets the user's requirements.
            Follow the standards of the selected discipline.
            """

        case .update:
            """
            Apply the requested changes to the existing work.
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
            Identify relevant elements and patterns in the supplied material.
            Avoid unsupported assumptions.
            """
        }
    }
}
