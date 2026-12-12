//
//  DBImage.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Displays a remote, bundled, or system image and can make it an accessible button.
///
/// The image fills the space it is given, so set a frame. A remote image shows
/// ``DBImageLoader`` while it downloads and the placeholder if it fails.
///
/// ## Example
///
/// ```swift
/// DBImage(model: .init(systemImage: "swift", bundle: .module, accessibilityLabel: "swift_logo"))
///     .frame(width: DBSize.size120, height: DBSize.size120)
///
/// DBImage(
///     model: .init(url: avatarURL, action: openProfile, accessibilityActionLabel: "open_profile"),
///     contentMode: .fill
/// )
/// .frame(width: DBSize.size52, height: DBSize.size52)
/// .clipShape(Circle())
/// ```
public struct DBImage: View {

    private let model: DBImageModel
    private let contentMode: DBImageContentMode

    /// Creates an image view.
    ///
    /// - Parameters:
    ///   - model: The source, fallback, accessibility labels and action.
    ///   - contentMode: How the image occupies its frame.
    public init(model: DBImageModel, contentMode: DBImageContentMode = .fit) {
        self.model = model
        self.contentMode = contentMode
    }

    public var body: some View {
        if let action = model.action {
            Button(action: action) {
                framedImage
                    .frame(minWidth: DBSize.minimumTouchTarget, minHeight: DBSize.minimumTouchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(
                model.accessibilityActionLabel ?? model.accessibilityLabel ?? "Image action",
                bundle: model.bundle ?? .module
            ))
        } else if let label = model.accessibilityLabel {
            framedImage.accessibilityLabel(Text(label, bundle: model.bundle ?? .module))
        } else {
            framedImage
        }
    }

    private var framedImage: some View {
        imageContent.frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private var imageContent: some View {
        if let url = model.url {
            remoteImage(url)
        } else if let resource = model.imageResource {
            configuredImage(Image(resource))
        } else if let name = model.imageName, !name.isEmpty {
            configuredImage(Image(name, bundle: model.bundle ?? .module))
        } else if let symbol = model.systemImage, !symbol.isEmpty {
            configuredImage(Image(systemName: symbol))
        } else {
            placeholderView
        }
    }

    @ViewBuilder
    private func remoteImage(_ url: URL) -> some View {
        AsyncImage(
            url: url,
            transaction: Transaction(
                animation: .easeInOut(duration: 0.3)
            )
        ) { phase in
            switch phase {
            case .empty:
                DBImageLoader()
                    .transition(.opacity)

            case .success(let image):
                configuredImage(image)
                    .transition(.opacity)

            case .failure:
                placeholderView
                    .transition(.opacity)

            @unknown default:
                placeholderView
            }
        }
    }

    @ViewBuilder
    private func configuredImage(_ image: Image) -> some View {
        switch contentMode {
        case .fit:
            image
                .resizable()
                .scaledToFit()
        case .fill:
            image
                .resizable()
                .scaledToFill()
        }
    }

    private var placeholderView: some View {
        configuredImage(
            model.placeholder
                ?? Image(systemName: "photo")
        )
    }
}

#if DEBUG

private struct DBImageExampleImpl: View {

    var body: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: DBSpacing.space24
            ) {
                example(
                    "Asset",
                    model: .init(imageName: "devbro_bird")
                )

                example(
                    "SF Symbol",
                    model: .init(systemImage: "swift")
                )

                example(
                    "Remote",
                    model: .init(
                        url: URL(string: "https://picsum.photos/300")
                    )
                )

                example(
                    "Placeholder",
                    model: .init()
                )

                example(
                    "Custom Placeholder",
                    model: .init(
                        placeholder: Image(systemName: "person.crop.circle")
                    )
                )
            }
            .padding(DBSpacing.space24)
        }
    }

    private func example(
        _ title: String,
        model: DBImageModel
    ) -> some View {
        VStack(spacing: DBSpacing.space12) {
            DBImage(model: model)
                .frame(width: DBSize.size120, height: DBSize.size120)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview("DBImage · Components") {
    DBImageExampleImpl()
}

#endif
