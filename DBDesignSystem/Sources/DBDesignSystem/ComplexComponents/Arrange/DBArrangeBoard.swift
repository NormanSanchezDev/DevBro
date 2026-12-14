//
//  DBArrangeBoard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// Blocks of code to place in named slots.
///
/// A block can be dragged onto a slot. The same can be done without dragging, which is what
/// assistive technologies use: tap a block and then a slot. Tapping a filled slot with no
/// block selected empties it.
///
/// ## Example
///
/// ```swift
/// DBArrangeBoard(model: .init(
///     slots: [.init(id: "update", label: "Update")],
///     blocks: [.init(id: "increment", text: "i++")],
///     selectedID: selected,
///     onSelect: { selected = $0 },
///     onPlace: { block, slot in viewModel.place(block, in: slot) },
///     onRemove: { viewModel.remove(from: $0) }
/// ))
/// ```
public struct DBArrangeBoard: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBArrangeBoardModel

    /// Creates the board.
    ///
    /// - Parameter model: The slots, the free blocks and the actions.
    public init(model: DBArrangeBoardModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            ForEach(model.slots) { slot in
                slotView(slot)
            }
            VStack(alignment: .leading, spacing: DBSpacing.space8) {
                ForEach(model.blocks) { block in
                    blockView(block)
                }
            }
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DBRadius.radius14, style: .continuous)
    }

    // MARK: - Slot
    private func slotView(_ slot: DBArrangeSlot) -> some View {
        Button {
            model.tap(slot)
        } label: {
            VStack(alignment: .leading, spacing: DBSpacing.space4) {
                Text(verbatim: slot.label)
                    .dbTypography(theme.typography.label)
                    .foregroundStyle(theme.colors.secondaryText)
                HStack(spacing: DBSpacing.space8) {
                    content(of: slot)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let outcome = slot.outcome {
                        Image(systemName: outcome == .correct ? "checkmark" : "xmark")
                            .foregroundStyle(stroke(of: slot))
                            .accessibilityHidden(true)
                    }
                }
            }
            .padding(DBSpacing.space12)
            .frame(maxWidth: .infinity, minHeight: DBSize.minimumTouchTarget, alignment: .leading)
            .background(theme.colors.surface, in: shape)
            .overlay {
                shape.strokeBorder(
                    stroke(of: slot),
                    style: StrokeStyle(
                        lineWidth: DBSize.selectionBorder,
                        dash: slot.text == nil ? [DBSize.size8] : []
                    )
                )
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .dropDestination(for: String.self) { items, _ in
            model.drop(items, on: slot)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(outcomeLabel(of: slot))
    }

    @ViewBuilder
    private func content(of slot: DBArrangeSlot) -> some View {
        if let text = slot.text, let blockID = slot.blockID {
            code(text)
                .draggable(blockID)
        } else {
            Text("arrange_empty", bundle: .module)
                .dbTypography(theme.typography.label)
                .foregroundStyle(theme.colors.secondaryText)
        }
    }

    private func stroke(of slot: DBArrangeSlot) -> Color {
        switch slot.outcome {
        case .correct: theme.colors.successText
        case .incorrect: theme.colors.error
        case nil: model.selectedID == nil ? theme.colors.border : theme.colors.action
        }
    }

    private func outcomeLabel(of slot: DBArrangeSlot) -> Text {
        switch slot.outcome {
        case .correct: Text("answer_correct", bundle: .module)
        case .incorrect: Text("answer_incorrect", bundle: .module)
        case nil: Text(verbatim: "")
        }
    }

    // MARK: - Block
    private func blockView(_ block: DBArrangeBlock) -> some View {
        let isSelected = model.selectedID == block.id
        return Button {
            model.onSelect(block.id)
        } label: {
            HStack(spacing: DBSpacing.space8) {
                Image(systemName: "line.3.horizontal")
                    .foregroundStyle(theme.colors.secondaryText)
                    .accessibilityHidden(true)
                code(block.text)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(DBSpacing.space12)
            .frame(maxWidth: .infinity, minHeight: DBSize.minimumTouchTarget, alignment: .leading)
            .background(isSelected ? theme.colors.selection : theme.colors.elevatedSurface, in: shape)
            .overlay {
                shape.strokeBorder(
                    isSelected ? theme.colors.action : theme.colors.border,
                    lineWidth: isSelected ? DBSize.selectionBorder : DBSize.hairline
                )
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .draggable(block.id)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(Text("arrange_block_hint", bundle: .module))
    }

    private func code(_ text: String) -> some View {
        Text(verbatim: text)
            .font(.system(.callout, design: .monospaced))
            .foregroundStyle(theme.colors.primaryText)
            .multilineTextAlignment(.leading)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBArrangeBoard(model: .init(
        slots: [
            .init(id: "start", label: "Start", blockID: "init", text: "let i = 0", outcome: .correct),
            .init(id: "condition", label: "Condition")
        ],
        blocks: [.init(id: "less", text: "i < 5"), .init(id: "increment", text: "i++")],
        selectedID: "less",
        onSelect: { _ in },
        onPlace: { _, _ in },
        onRemove: { _ in }
    ))
    .padding(DBSpacing.medium)
}
#endif
