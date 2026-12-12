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

    private let viewModel: SplashViewModel
    private let onFinish: () -> Void

    public init(
        icon: Image,
        duration: Duration,
        onFinish: @escaping () -> Void
    ) {
        viewModel = SplashViewModel(icon: icon, duration: duration)
        self.onFinish = onFinish
    }

    public var body: some View {
        DBBackground(isAnimated: false) {
            VStack(spacing: DBSpacing.small) {
                viewModel.icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: DBSize.size168, height: DBSize.size168)
                    .scaleEffect(isAnimating ? 1 : 0.86)
                    .rotationEffect(.degrees(isAnimating ? 0 : -5))
                    .shadow(color: theme.colors.accent.opacity(0.32), radius: DBShadow.glowRadius, y: DBShadow.glowOffset)
                    .accessibilityHidden(true)
                DBText(model: viewModel.name)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
        .task {
            do {
                try await Task.sleep(for: viewModel.duration)
            } catch {
                return
            }
            onFinish()
        }
        .accessibilityAddTraits(.isModal)
    }
}


private struct SplashViewModel {
    let icon: Image
    let duration: Duration
    let name = DBTextModel("DevBro", type: .title)
}
