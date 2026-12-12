import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers

extension CGImage {
    /// The size in pixels, which equals points at the default `ImageRenderer` scale.
    var size: CGSize { CGSize(width: width, height: height) }

    /// A PNG encoding used to compare rendered pixels.
    func pngData() throws -> Data {
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, self, nil)
        #expect(CGImageDestinationFinalize(destination))
        return data as Data
    }
}
