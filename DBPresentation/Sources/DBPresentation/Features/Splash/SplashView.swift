//
//  SplashView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

public struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dbTheme) private var theme
    @State private var isAnimating = false

    private let icon: Image
    private let duration: Duration
    private let onFinish: () -> Void

    public init(
        icon: Image,
        duration: Duration,
        onFinish: @escaping () -> Void
    ) {
        self.icon = icon
        self.duration = duration
        self.onFinish = onFinish
    }

    public var body: some View {
        DBBackground(isAnimated: false) {
            icon
                .resizable()
                .scaledToFit()
                .frame(width: 168, height: 168)
                .scaleEffect(isAnimating ? 1 : 0.86)
                .rotationEffect(.degrees(isAnimating ? 0 : -5))
                .shadow(
                    color: theme.colors.accent.opacity(0.32),
                    radius: 28,
                    x: 0,
                    y: 12
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(true)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
        .task {
            do {
                try await Task.sleep(for: duration)
            } catch {
                return
            }
            onFinish()
        }
        .accessibilityAddTraits(.isModal)
    }
}
