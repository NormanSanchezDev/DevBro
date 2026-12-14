//
//  DBArtworkTint.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// The color pairs of decorative artwork. They look the same in light and dark appearance
/// and are dark enough for white text.
///
/// ## Example
///
/// ```swift
/// let artwork = DBCardArtwork(tint: .teal, symbols: ["iphone", "applewatch"])
/// ```
public enum DBArtworkTint: CaseIterable, Sendable {
    /// Deep indigo.
    case indigo
    /// Deep teal.
    case teal
    /// Deep green.
    case forest
    /// Burnt orange.
    case orange
    /// Strong blue.
    case blue
    /// Deep magenta.
    case magenta

    /// The hexadecimal values of the top and bottom of the gradient.
    var values: (top: UInt32, bottom: UInt32) {
        switch self {
        case .indigo: (0x312E81, 0x4F46E5)
        case .teal: (0x134E4A, 0x0F766E)
        case .forest: (0x052E16, 0x166534)
        case .orange: (0x7C2D12, 0xC2410C)
        case .blue: (0x172554, 0x1D4ED8)
        case .magenta: (0x581C87, 0xA21CAF)
        }
    }

    /// The color of the top of the gradient.
    var top: Color { Self.color(values.top) }
    /// The color of the bottom of the gradient, also used for solid accents.
    var bottom: Color { Self.color(values.bottom) }

    private static func color(_ value: UInt32) -> Color {
        Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
