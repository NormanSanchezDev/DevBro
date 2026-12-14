//
//  View.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

public extension View {
    /// Draws a themed fill behind the view.
    ///
    /// - Parameter style: The fill to draw.
    /// - Returns: The view over the chosen fill.
    func dbBackgroundStyle(
        _ style: DBBackgroundStyle = .surface
    ) -> some View {
        modifier(
            DBBackgroundModifier(style: style)
        )
    }
}
