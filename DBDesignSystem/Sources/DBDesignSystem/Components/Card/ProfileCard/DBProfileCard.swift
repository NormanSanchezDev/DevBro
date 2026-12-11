//
//  DBProfileCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//


import SwiftUI

public struct DBProfileCard: View {

    private let model: DBProfileCardModel
    private let onAction: () -> Void

    public init(
        model: DBProfileCardModel,
        onAction: @escaping () -> Void = {}
    ) {
        self.model = model
        self.onAction = onAction
    }

    public var body: some View {
        GeometryReader { geometry in
            ZStack {
                backgroundImage

                ambientOverlay

                VStack(spacing: 0) {
                    header

                    Spacer(minLength: 0)

                    footer
                }
                .padding(28)
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 44,
                    style: .continuous
                )
            )
        }
        .aspectRatio(0.73, contentMode: .fit)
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
        VStack(spacing: 10) {

            Text(model.title, bundle: model.bundle ?? .module)
                .font(
                    .system(
                        size: 30,
                        weight: .semibold,
                        design: .rounded
                    )
                )
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            HStack(spacing: 8) {

                ProgressView()
                    .tint(.white)

                Text(model.status, bundle: model.bundle ?? .module)
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack(alignment: .center, spacing: 12) {

            DBImage(model: model.avatar)
                .frame(width: 38, height: 38)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {

                Text(model.username)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(model.timestamp)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.75))
            }

            Spacer(minLength: 8)

            Button(action: onAction) {
                Label(
                    title: {
                        Text(model.actionTitle, bundle: model.bundle ?? .module)
                    },
                    icon: {
                        Image(systemName: model.actionIcon)
                    }
                )
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.black)
                .padding(.horizontal, 18)
                .frame(height: 52)
                .background(
                    .white,
                    in: RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                )
            }
            .buttonStyle(.plain)
        }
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
                .padding(16)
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
