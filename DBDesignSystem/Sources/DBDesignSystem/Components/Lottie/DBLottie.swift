//
//  DBLottie.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Reserves an API for animation playback. The current view renders empty content.
///
/// - Warning: Don't use it to show an animation yet. Nothing appears on screen.
///
/// ## Example
///
/// ```swift
/// DBLottie(model: .init(lottie: "welcome", width: 200, height: 200))
/// ```
public struct DBLottie: View {

    let model: DBLottieModel

    /// Creates the placeholder view.
    ///
    /// - Parameter model: The animation the view will play once it is implemented.
    public init(model: DBLottieModel) {
        self.model = model
    }
    
    public var body: some View {
        
    }
}
