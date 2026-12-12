//
//  DBProfileCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Displays a profile over an image, with an avatar, metadata, and a footer action.
///
/// The footer stacks vertically at accessibility text sizes.
///
/// ## Example
///
/// ```swift
/// DBProfileCard(model: profile) {
///     viewModel.addMember()
/// }
/// .padding(DBSpacing.space16)
/// ```
public struct DBProfileCard: View {
    @Environment(\.dbTheme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let model: DBProfileCardModel
    private let onAction: () -> Void

    /// Creates a profile card.
    ///
    /// - Parameters:
    ///   - model: The texts, images and footer button.
    ///   - onAction: Runs when the footer button is pressed.
    public init(
        model: DBProfileCardModel,
        onAction: @escaping () -> Void = {}
    ) {
        self.model = model
        self.onAction = onAction
    }

    public var body: some View {
        ZStack {
            Color.clear.aspectRatio(0.73, contentMode: .fit)

            VStack(spacing: DBSpacing.space12) {
                header
                Spacer(minLength: DBSpacing.space8)
                footer
            }
            .padding(DBSpacing.space28)
        }
        .background {
            ZStack {
                backgroundImage
                ambientOverlay
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: DBRadius.radius44, style: .continuous))
    }

    // MARK: - Background

    private var backgroundImage: some View {
        DBImage(model: model.image, contentMode: model.imageMode)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
    }

    // MARK: - Ambient Overlay

    private var ambientOverlay: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {

                // Bottom atmospheric blur
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .frame(height: geometry.size.height * 0.30)
                    .mask {
                        LinearGradient(
                            colors: [
                                .clear,
                                .black.opacity(0.45),
                                .black
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }

                // Ambient color
                LinearGradient(
                    colors: [
                        .clear,
                        Color(
                            red: 0.42,
                            green: 0.48,
                            blue: 0.12
                        )
                        .opacity(0.55)
                    ],
                    startPoint: .center,
                    endPoint: .bottom
                )
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: DBSpacing.space10) {

            Text(model.title, bundle: model.bundle ?? .module)
                .dbTypography(theme.typography.title)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: DBSpacing.space8) {

                ProgressView()
                    .tint(.white)

                Text(model.status, bundle: model.bundle ?? .module)
                    .dbTypography(theme.typography.body)
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(DBSpacing.space12)
        .background(.black.opacity(0.72), in: RoundedRectangle(cornerRadius: DBRadius.radius14))
    }

    // MARK: - Footer

    private var footer: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: DBSpacing.space12))
            : AnyLayout(HStackLayout(alignment: .center, spacing: DBSpacing.space12))
        return layout {

            DBImage(model: model.avatar)
                .frame(width: DBSize.size38, height: DBSize.size38)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: DBSpacing.space4) {

                Text(model.username)
                    .dbTypography(theme.typography.body)
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Text(model.timestamp)
                    .dbTypography(theme.typography.label)
                    .foregroundStyle(.white.opacity(0.75))
            }

            if !dynamicTypeSize.isAccessibilitySize {
                Spacer(minLength: DBSpacing.space8)
            }

            Button(action: onAction) {
                Label(
                    title: {
                        Text(model.actionTitle, bundle: model.bundle ?? .module)
                    },
                    icon: {
                        Image(systemName: model.actionIcon)
                    }
                )
                .dbTypography(theme.typography.subtitle)
                .foregroundStyle(.black)
                .padding(.horizontal, DBSpacing.space18)
                .padding(.vertical, DBSpacing.space8)
                .frame(minHeight: DBSize.size52)
                .background(
                    .white,
                    in: RoundedRectangle(
                        cornerRadius: DBRadius.radius18,
                        style: .continuous
                    )
                )
            }
            .buttonStyle(.plain)
        }
        .padding(DBSpacing.space12)
        .background(.black.opacity(0.72), in: RoundedRectangle(cornerRadius: DBRadius.radius14))
    }
}


#if DEBUG

private struct DBProfileCardExampleImpl: View {

    var body: some View {
        DBBackground {
            ScrollView {
                DBProfileCard(
                    model: .init(
                        title: LocalizedStringKey("Marline Bettyje"),
                        status: LocalizedStringKey("Connecting"),
                        image: .init(
                            imageName: "profile_example"
                        ),
                        avatar: .init(
                            imageName: "avatar_example"
                        ),
                        username: "@user291057",
                        timestamp: "23m ago",
                        actionTitle: LocalizedStringKey("action")
                    )
                ) {
                    print("Add Member tapped")
                }
                .padding(DBSpacing.space16)
            }
        }
    }
}

#Preview("DBProfileCard · Light") {
    DBProfileCardExampleImpl()
        .preferredColorScheme(.light)
}

#Preview("DBProfileCard · Dark") {
    DBProfileCardExampleImpl()
        .preferredColorScheme(.dark)
}

#endif
