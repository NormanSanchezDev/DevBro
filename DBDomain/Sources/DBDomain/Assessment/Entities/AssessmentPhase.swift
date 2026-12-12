//
//  AssessmentPhase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// The four ordered stages of the adaptive assessment.
public enum AssessmentPhase: Int, Codable, Sendable, CaseIterable {
    case foundations = 1
    case softwareDesign
    case advancedEngineering
    case engineeringJudgment
}
