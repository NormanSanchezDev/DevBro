//
//  DBArtworkBackground.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// Draws a ``DBCardArtwork``. It is decorative, so assistive technologies skip it.
struct DBArtworkBackground: View {
    /// Where each symbol goes, as fractions of the card, with its size and tilt.
    private struct Placement {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let degrees: Double
    }

    private static let placements = [
        Placement(x: 0.86, y: 0.34, size: DBSize.size105, degrees: -12),
        Placement(x: 0.62, y: 0.78, size: DBSize.size52, degrees: 10),
        Placement(x: 0.42, y: 0.18, size: DBSize.size38, degrees: -6)
    ]

    let artwork: DBCardArtwork

    var body: some View {
        LinearGradient(
            colors: [artwork.tint.top, artwork.tint.bottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            GeometryReader { proxy in
                ForEach(Array(zip(artwork.symbols, Self.placements).enumerated()), id: \.offset) { _, pair in
                    Image(systemName: pair.0)
                        .resizable()
                        .scaledToFit()
                        .frame(width: pair.1.size, height: pair.1.size)
                        .rotationEffect(.degrees(pair.1.degrees))
                        .position(x: proxy.size.width * pair.1.x, y: proxy.size.height * pair.1.y)
                        .foregroundStyle(.white.opacity(0.16))
                }
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBArtworkBackground(artwork: .init(tint: .indigo, symbols: ["curlybraces", "function", "arrow.triangle.branch"]))
        .frame(height: DBSize.size168)
}
#endif
