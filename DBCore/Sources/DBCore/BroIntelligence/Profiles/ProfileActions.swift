//
//  ProfileActions.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

@Generable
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
