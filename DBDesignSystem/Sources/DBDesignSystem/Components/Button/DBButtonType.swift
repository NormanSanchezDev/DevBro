//
//  DBButtonType.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

/// Selects the prominence and availability of a themed button.
public enum DBButtonType: String, CaseIterable, Identifiable {
    case primary
    case secondary
    case tertiary
    case disabled

    public var id: Self { self }
}
