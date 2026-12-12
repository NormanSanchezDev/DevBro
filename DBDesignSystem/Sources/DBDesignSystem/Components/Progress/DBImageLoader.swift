//
//  DBImageLoader.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Displays an image-loading surface with a shimmer that respects Reduce Motion.
///
/// It fills the space it is given, so set a frame. ``DBImage`` shows it while a
/// remote image downloads.
///
/// ## Example
///
/// ```swift
/// DBImageLoader()
///     .frame(width: DBSize.size120, height: DBSize.size120)
/// ```
public struct DBImageLoader: View {

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isAnimating = false

    /// Creates the loading surface.
    public init() {}

    public var body: some View {
        RoundedRectangle(cornerRadius: DBRadius.radius16, style: .continuous)
            .fill(
                colorScheme == .dark
                    ? Color.white.opacity(0.07)
                    : Color.black.opacity(0.05)
            )
            .overlay {
                GeometryReader { geometry in
                    if !reduceMotion {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .clear,
                                        .white.opacity(
                                            colorScheme == .dark ? 0.08 : 0.5
                                        ),
                                        .clear
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * 0.6)
                            .rotationEffect(.degrees(15))
                            .offset(
                                x: isAnimating
                                    ? geometry.size.width * 1.5
                                    : -geometry.size.width
                            )
                            .animation(
                                .linear(duration: 1.6)
                                    .repeatForever(autoreverses: false),
                                value: isAnimating
                            )
                    }
                }
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: DBRadius.radius16,
                        style: .continuous
                    )
                )
            }
            .onAppear {
                isAnimating = true
            }
            .onDisappear {
                isAnimating = false
            }
            .accessibilityLabel("Loading image")
    }
}
