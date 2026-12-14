//
//  DBArrangeBoardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The slots, the free blocks and the actions of a ``DBArrangeBoard``.
///
/// ## Example
///
/// ```swift
/// let model = DBArrangeBoardModel(
///     slots: [.init(id: "update", label: "Update")],
///     blocks: [.init(id: "increment", text: "i++")],
///     selectedID: nil,
///     onSelect: { viewModel.select($0) },
///     onPlace: { viewModel.place($0, in: $1) },
///     onRemove: { viewModel.remove(from: $0) }
/// )
/// ```
public struct DBArrangeBoardModel {
    let slots: [DBArrangeSlot]
    let blocks: [DBArrangeBlock]
    let selectedID: String?
    let onSelect: (String) -> Void
    let onPlace: (String, String) -> Void
    let onRemove: (String) -> Void

    /// Creates the content of a board.
    ///
    /// - Parameters:
    ///   - slots: The gaps in reading order.
    ///   - blocks: The blocks that are not placed yet.
    ///   - selectedID: The block chosen by tapping, waiting for a slot.
    ///   - onSelect: Runs with a block identifier when it is tapped.
    ///   - onPlace: Runs with a block and a slot identifier, by tapping or dropping.
    ///   - onRemove: Runs with a slot identifier when its block has to leave it.
    public init(
        slots: [DBArrangeSlot],
        blocks: [DBArrangeBlock],
        selectedID: String?,
        onSelect: @escaping (String) -> Void,
        onPlace: @escaping (String, String) -> Void,
        onRemove: @escaping (String) -> Void
    ) {
        self.slots = slots
        self.blocks = blocks
        self.selectedID = selectedID
        self.onSelect = onSelect
        self.onPlace = onPlace
        self.onRemove = onRemove
    }

    /// Places the selected block, or empties the slot when nothing is selected.
    func tap(_ slot: DBArrangeSlot) {
        if let selectedID {
            onPlace(selectedID, slot.id)
        } else if slot.blockID != nil {
            onRemove(slot.id)
        }
    }

    /// Accepts a drop of a known block, wherever it was dragged from.
    func drop(_ items: [String], on slot: DBArrangeSlot) -> Bool {
        guard let id = items.first,
              blocks.contains(where: { $0.id == id }) || slots.contains(where: { $0.blockID == id })
        else { return false }
        onPlace(id, slot.id)
        return true
    }
}
