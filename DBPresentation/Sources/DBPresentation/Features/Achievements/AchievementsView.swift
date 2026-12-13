//
//  AchievementsView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

struct AchievementsView: View {
    @State private var viewModel: AchievementsViewModel

    // MARK: - Initializer
    init(viewModel: AchievementsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        DBChildView(header: viewModel.uiState.header) {
            ForEach(viewModel.achievements) { achievement in
                DBCard(model: viewModel.uiState.card(for: achievement))
                    .opacity(achievement.isUnlocked ? 1 : 0.5)
                    .accessibilityIdentifier("achievement_\(achievement.kind.rawValue)")
            }
        }
        .task { await viewModel.load() }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    AchievementsView(viewModel: .init(
        user: .preview,
        session: .preview(root: .main),
        get: AppDependencies.preview.practice.achievements
    ))
}
#endif
