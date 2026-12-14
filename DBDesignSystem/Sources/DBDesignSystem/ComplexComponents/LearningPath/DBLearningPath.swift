//
//  DBLearningPath.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// A path of points that zigzags downwards, one per step to learn.
///
/// Completed points show a check, the current one is highlighted and the locked ones
/// cannot be pressed. It does not scroll by itself.
///
/// ## Example
///
/// ```swift
/// ScrollView {
///     DBLearningPath(model: .init(
///         nodes: [
///             .init(id: "one", title: "Variables", state: .completed),
///             .init(id: "two", title: "Loops", state: .current)
///         ],
///         tint: .indigo,
///         onSelect: { id in print(id) }
///     ))
/// }
/// ```
public struct DBLearningPath: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBLearningPathModel

    /// Creates a path.
    ///
    /// - Parameter model: The points, their color and what a press does.
    public init(model: DBLearningPathModel) {
        self.model = model
    }

    public var body: some View {
        VStack(spacing: DBSpacing.none) {
            ForEach(Array(model.nodes.enumerated()), id: \.element.id) { index, node in
                if index > 0 {
                    connector(to: index)
                }
                point(node)
                    .offset(x: Self.offset(at: index))
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// The horizontal position of a point: center, right, center, left and again.
    static func offset(at index: Int) -> CGFloat {
        let pattern: [CGFloat] = [0, DBSize.size68, 0, -DBSize.size68]
        return pattern[index % pattern.count]
    }

    // MARK: - Connector

    private func connector(to index: Int) -> some View {
        DBLearningPathConnector(start: Self.offset(at: index - 1), end: Self.offset(at: index))
            .stroke(
                model.nodes[index].state == .locked ? theme.colors.border : model.tint.bottom,
                style: StrokeStyle(
                    lineWidth: DBSize.selectionBorder * 2,
                    lineCap: .round,
                    dash: [DBSpacing.space4, DBSpacing.space12]
                )
            )
            .frame(height: DBSpacing.space44)
            .padding(.vertical, DBSpacing.space4)
            .accessibilityHidden(true)
    }

    // MARK: - Point

    private func point(_ node: DBLearningPathNode) -> some View {
        Button {
            model.onSelect(node.id)
        } label: {
            VStack(spacing: DBSpacing.space8) {
                badge(node.state)
                Text(verbatim: node.title)
                    .dbTypography(theme.typography.label)
                    .foregroundStyle(node.state == .locked ? theme.colors.secondaryText : theme.colors.primaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: DBSize.size168)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(node.state == .locked)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: node.title))
        .accessibilityValue(Text(status(node.state), bundle: .module))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(node.id)
    }

    private func badge(_ state: DBLearningPathNode.State) -> some View {
        Image(systemName: symbol(state))
            .dbTypography(theme.typography.subtitle)
            .foregroundStyle(state == .locked ? theme.colors.secondaryText : .white)
            .frame(width: DBSize.size68, height: DBSize.size68)
            .background(state == .locked ? theme.colors.elevatedSurface : model.tint.bottom, in: .circle)
            .padding(DBSpacing.space5)
            .overlay {
                Circle().strokeBorder(
                    state == .current ? model.tint.bottom : .clear,
                    lineWidth: DBSize.selectionBorder * 2
                )
            }
            .shadow(color: .black.opacity(0.1), radius: DBShadow.cardRadius, y: DBShadow.cardOffset)
    }

    private func symbol(_ state: DBLearningPathNode.State) -> String {
        switch state {
        case .completed: "checkmark"
        case .current: "star.fill"
        case .locked: "lock.fill"
        }
    }

    private func status(_ state: DBLearningPathNode.State) -> LocalizedStringKey {
        switch state {
        case .completed: "learning_path_completed"
        case .current: "learning_path_current"
        case .locked: "learning_path_locked"
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    ScrollView {
        DBLearningPath(model: .init(
            nodes: [
                .init(id: "one", title: "Algorithms", state: .completed),
                .init(id: "two", title: "Variables", state: .current),
                .init(id: "three", title: "Decisions", state: .locked),
                .init(id: "four", title: "Loops", state: .locked)
            ],
            tint: .indigo,
            onSelect: { _ in }
        ))
        .padding(DBSpacing.medium)
    }
}
#endif
