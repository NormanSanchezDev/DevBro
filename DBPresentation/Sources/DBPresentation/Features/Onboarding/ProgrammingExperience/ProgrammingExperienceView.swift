//
//  ProgrammingExperienceView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct ProgrammingExperienceView: View {
    @Environment(\.dbTheme) private var theme
    @State private var viewModel: ProgrammingExperienceViewModel

    // MARK: - Initializer
    public init(viewModel: ProgrammingExperienceViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        GeometryReader { geometry in
            let contentWidth = min(geometry.size.width, ProgrammingExperienceArtwork.maximumContentWidth)
            ScrollView {
                VStack(spacing: DBSpacing.none) {
                    illustration(width: contentWidth)
                    Spacer(minLength: DBSpacing.large)
                    choices
                        .padding(.horizontal, DBSpacing.space30)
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

    // MARK: - Content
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
        typealias Artwork = ProgrammingExperienceArtwork
        let scale = width / Artwork.canvasWidth
        return VStack(alignment: .leading, spacing: -Artwork.bubbleOverlap * scale) {
            Text(viewModel.uiState.introduction, bundle: .module)
                .dbTypography(theme.typography.subtitle)
                .foregroundStyle(DBColor.Violet.deep)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: DBSize.size68)
                .padding(.horizontal, DBSpacing.space24)
                .padding(.top, DBSpacing.space19)
                .padding(.bottom, DBSpacing.space44)
                .background {
                    viewModel.uiState.speechBubble
                        .resizable(capInsets: Artwork.bubbleCapInsets)
                        .accessibilityHidden(true)
                }
                .frame(width: max(0, min(Artwork.bubbleMaximumWidth, width - Artwork.bubbleSideAllowance)))
                .padding(.leading, DBSpacing.space30)
                .zIndex(1)

            ZStack(alignment: .topLeading) {
                DBImage(model: viewModel.uiState.cloud)
                    .frame(width: Artwork.cloudSize.width * scale, height: Artwork.cloudSize.height * scale)
                    .offset(x: Artwork.cloudOrigin.x * scale, y: Artwork.cloudOrigin.y * scale)

                Rectangle()
                    .fill(.clear)
                    .frame(width: Artwork.mascotWindowWidth * scale, height: Artwork.height * scale)
                    .overlay(alignment: .topLeading) {
                        DBImage(model: viewModel.uiState.mascot, contentMode: .fill)
                            .frame(width: Artwork.mascotImageSize.width * scale, height: Artwork.mascotImageSize.height * scale)
                            .offset(y: Artwork.mascotImageOffset * scale)
                    }
                    .clipped()
                    .offset(x: Artwork.mascotWindowOrigin * scale)
            }
            .frame(width: width, height: Artwork.height * scale, alignment: .topLeading)
            .accessibilityHidden(true)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    NavigationStack {
        ProgrammingExperienceView(viewModel: .init())
    }
    .preferredColorScheme(.dark)
}
#endif
