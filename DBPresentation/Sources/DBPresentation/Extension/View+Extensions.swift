//
//  View+Extensions.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

public extension View {
    func dismissKeyboardOnTap() -> some View {
        modifier(DismissKeyboardModifier())
    }
}

private struct DismissKeyboardModifier: ViewModifier {

    @FocusState private var isFocused: Bool

    func body(content: Content) -> some View {
        content
            .onTapGesture {
                isFocused = false
            }
    }
}
