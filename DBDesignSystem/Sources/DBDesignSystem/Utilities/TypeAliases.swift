//
//  TypeAliases.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// A callback without arguments or result.
///
/// ## Example
///
/// ```swift
/// let onClose: VoidClosure = {}
/// ```
public typealias VoidClosure = () -> Void

/// An optional localization key.
///
/// ## Example
///
/// ```swift
/// let subtitle: NullableString = nil
/// ```
public typealias NullableString = LocalizedStringKey?

/// A localization key.
///
/// ## Example
///
/// ```swift
/// let title: StringLocalized = "main_title"
/// ```
public typealias StringLocalized = LocalizedStringKey
