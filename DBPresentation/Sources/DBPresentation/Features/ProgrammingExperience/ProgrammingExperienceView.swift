//
//  ProgrammingExperienceView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

struct ProgrammingExperienceView: View {
    @Environment(\.dbTheme) private var theme
    @State private var viewModel: ProgrammingExperienceViewModel

    init(viewModel: ProgrammingExperienceViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        GeometryReader { geometry in
            let contentWidth = min(geometry.size.width, 480)
            ScrollView {
                VStack(spacing: 0) {
                    illustration(width: contentWidth)
                    Spacer(minLength: DBSpacing.large)
                    choices
                        .padding(.horizontal, 30)
                }
                .padding(.top, DBSpacing.space8)
                .padding(.bottom, DBSpacing.space8)
                .frame(width: contentWidth)
                .frame(minHeight: geometry.size.height)
                .frame(maxWidth: .infinity)
            }
            .defaultScrollAnchor(.top)
        }
        .background {
            LinearGradient(
                stops: [
                    .init(color: theme.colors.background, location: 0.57),
                    .init(color: theme.colorScheme == .dark ? DBColor.Violet.ink : theme.colors.selection, location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var choices: some View {
        VStack(alignment: .leading, spacing: DBSpacing.small) {
            let emphasis = Text(viewModel.uiState.questionEmphasis, bundle: .module)
                .foregroundStyle(theme.colors.accent)
            Text(viewModel.uiState.question(emphasis: emphasis), bundle: .module)
                .dbTypography(theme.typography.title)
                .foregroundStyle(theme.colors.primaryText)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)

            DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
            ForEach(viewModel.uiState.options) { option in
                DBButtonCard(model: option.card) {
                    viewModel.select(option.experience)
                }
                .disabled(viewModel.busy)
            }
        }
    }

    private func illustration(width: CGFloat) -> some View {
        let scale = width / 402
        return VStack(alignment: .leading, spacing: -37 * scale) {
            Text(viewModel.uiState.introduction, bundle: .module)
                .dbTypography(theme.typography.subtitle)
                .foregroundStyle(DBColor.Violet.deep)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 68)
                .padding(.horizontal, 24)
                .padding(.top, 19)
                .padding(.bottom, 44)
                .background {
                    viewModel.uiState.speechBubble
                        .resizable(capInsets: EdgeInsets(top: 24, leading: 24, bottom: 46, trailing: 24))
                        .accessibilityHidden(true)
                }
                .frame(width: max(0, min(287, width - 60)))
                .padding(.leading, 30)
                .zIndex(1)

            ZStack(alignment: .topLeading) {
                DBImage(model: viewModel.uiState.cloud)
                    .frame(width: 155 * scale, height: 86 * scale)
                    .offset(x: 162 * scale, y: 59 * scale)

                // The Figma image layer crops the square source at the right edge of the screen.
                Rectangle()
                    .fill(.clear)
                    .frame(width: 213 * scale, height: 238 * scale)
                    .overlay(alignment: .topLeading) {
                        DBImage(model: viewModel.uiState.mascot, contentMode: .fill)
                            .frame(width: 338.6 * scale, height: 339.2 * scale)
                            .offset(y: -45.6 * scale)
                    }
                    .clipped()
                    .offset(x: 189 * scale)
            }
            .frame(width: width, height: 238 * scale, alignment: .topLeading)
            .accessibilityHidden(true)
        }
    }
}

#Preview {
    NavigationStack {
        ProgrammingExperienceView(viewModel: .init())
    }
    .preferredColorScheme(.dark)
}
