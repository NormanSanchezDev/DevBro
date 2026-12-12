//
//  AssessmentSyncStatus.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Whether a completed assessment already reached the account.
public enum AssessmentSyncStatus: String, Codable, Sendable {
    case pending
    case synced
}
