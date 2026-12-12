//
//  DBProgress.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Reserves an API for progress feedback. The current view renders empty content.
///
/// - Warning: It has no public initializer, so other modules can't create it. Use
///   ``DBFlowFeedback`` or SwiftUI's `ProgressView` to report progress.
public struct DBProgress: View {
    public var body: some View {
        EmptyView()
    }
}
