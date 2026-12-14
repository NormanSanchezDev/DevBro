//
//  ActivityResponse.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// What the person answered to a ``LessonActivity``.
public enum ActivityResponse: Hashable, Sendable {
    case choice(String)
    /// The block placed in each slot.
    case arrange([String: String])
}
