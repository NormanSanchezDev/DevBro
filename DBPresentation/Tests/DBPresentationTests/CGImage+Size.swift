import CoreGraphics

extension CGImage {
    /// The size in pixels, which equals points at the default `ImageRenderer` scale.
    var size: CGSize { CGSize(width: width, height: height) }
}
