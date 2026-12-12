//
//  AssessmentDimension.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// A scored competency that groups evidence from several knowledge areas.
public enum AssessmentDimension: String, Codable, Sendable, CaseIterable, CodingKeyRepresentable {
    case fundamentals
    case problemSolving
    case softwareDesign
    case architecture
    case engineeringJudgment
}
