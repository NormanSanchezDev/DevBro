//
//  DBImageContentMode.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

/// Controls whether an image fits within its frame or fills the frame.
///
/// ## Example
///
/// ```swift
/// DBImage(model: .init(url: coverURL), contentMode: .fill)
///     .frame(height: DBSize.size200)
///     .clipped()
/// ```
public enum DBImageContentMode {
    /// Shows the whole image, leaving empty space if the proportions differ.
    case fit
    /// Covers the frame and can overflow it, so clip the view.
    case fill
}
