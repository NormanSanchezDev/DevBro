//
//  HeaderModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Supplies a localized title and subtitle and an optional title color.
public struct DBHeaderModel {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let color: Color?
    let bundle: Bundle
    
    public init(title: LocalizedStringKey, subtitle: LocalizedStringKey, color: Color? = nil, bundle: Bundle) {
        self.title = title
        self.subtitle = subtitle
        self.color = color
        self.bundle = bundle
    }
}
