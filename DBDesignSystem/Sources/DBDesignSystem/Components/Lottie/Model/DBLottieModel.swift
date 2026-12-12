//
//  DBLottieModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Names an animation and the size a ``DBLottie`` should give it.
///
/// ## Example
///
/// ```swift
/// let model = DBLottieModel(lottie: "welcome", width: 200, height: 200)
/// ```
public struct DBLottieModel {
    /// The name of the animation resource.
    public let lottie: String
    /// The intended width in points.
    public let width: CGFloat
    /// The intended height in points.
    public let height: CGFloat

    /// Creates the animation description.
    ///
    /// - Parameters:
    ///   - lottie: The name of the animation resource.
    ///   - width: The intended width in points.
    ///   - height: The intended height in points.
    public init(lottie: String, width: CGFloat, height: CGFloat) {
        self.lottie = lottie
        self.width = width
        self.height = height
    }
}
