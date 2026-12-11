//
//  DBPlaceholder.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Presents a centered message with an optional illustration.
///
/// Use the placeholder for a short message or attribution. Text scales with
/// Dynamic Type. VoiceOver reads the text as a group and announces an image
/// separately when its model provides a label or an action.
///
/// ```swift
/// DBPlaceholder(model: .init(
///     title: "Powered by",
///     title2: "Apple Intelligence",
///     image: .init(systemImage: "apple.intelligence"),
///     imagePlacement: .bottom,
///     animatesSystemImage: true
/// ))
/// ```
public struct DBPlaceholder: View {
    @Environment(\.dbTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .headline) private var imageSize = DBSize.minimumTouchTarget
    private let model: DBPlaceholderModel

    /// Creates a placeholder from its content and image placement.
    public init(model: DBPlaceholderModel) {
        self.model = model
    }

    public var body: some View {
        VStack(spacing: DBSpacing.space8) {
            if model.imagePlacement == .top {
                illustration
            }
            VStack(spacing: DBSpacing.space4) {
                Text(verbatim: model.title)
                    .dbTypography(theme.typography.label)
                    .foregroundStyle(theme.colors.secondaryText)
                if let title2 = model.title2 {
                    Text(verbatim: title2)
                        .dbTypography(theme.typography.subtitle)
                        .foregroundStyle(theme.colors.primaryText)
                }
                if let description = model.description {
                    Text(verbatim: description)
                        .dbTypography(theme.typography.body)
                        .foregroundStyle(theme.colors.secondaryText)
                }
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            if model.imagePlacement == .bottom {
                illustration
            }
        }
        .padding(.horizontal, DBSpacing.space16)
        .padding(.vertical, DBSpacing.space12)
        .background {
            let shape = RoundedRectangle(cornerRadius: DBRadius.radius14)
            shape
                .fill(theme.colors.background)
                .overlay {
                    shape.fill(theme.colors.accent.opacity(0.10))
                }
        }
    }

    @ViewBuilder
    private var illustration: some View {
        if let image = model.image {
            imageView(for: image)
                .frame(width: imageSize, height: imageSize)
                .accessibilityHidden(image.accessibilityLabel == nil && image.action == nil)
        }
    }

    @ViewBuilder
    private func imageView(for image: DBImageModel) -> some View {
        if model.animatesSystemImage,
           image.url == nil,
           image.imageResource == nil,
           image.imageName?.isEmpty ?? true,
           image.systemImage?.isEmpty == false {
            if reduceMotion {
                gradientImage(image, offset: 0)
            } else {
                TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
                    let phase = context.date.timeIntervalSinceReferenceDate * (2 * .pi / 3.2)
                    gradientImage(image, offset: sin(phase) * 0.4)
                }
            }
        } else {
            DBImage(model: image)
                .foregroundStyle(theme.colors.accent)
        }
    }

    private func gradientImage(_ image: DBImageModel, offset: Double) -> some View {
        let accent = theme.colors.accent
        let highlight = theme.colorScheme == .dark ? theme.colors.action : DBColor.Violet.accent
        return DBImage(model: image)
            .symbolRenderingMode(.monochrome)
            .foregroundStyle(
                LinearGradient(
                    colors: [accent, highlight, accent],
                    startPoint: UnitPoint(x: offset, y: offset),
                    endPoint: UnitPoint(x: 1 + offset, y: 1 + offset)
                )
            )
    }
}
