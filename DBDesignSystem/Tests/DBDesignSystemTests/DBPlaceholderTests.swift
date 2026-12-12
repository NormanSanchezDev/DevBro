import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: [ColorScheme.light, .dark])
func placeholderRendersItsImageAboveOrBelowTheSameText(colorScheme: ColorScheme) throws {
    func render(_ placement: DBPlaceholderImagePlacement, image: DBImageModel?) throws -> CGImage {
        let placeholder = DBPlaceholder(model: .init(
            title: "Powered by",
            title2: "Apple Intelligence",
            description: "On-device assistance",
            image: image,
            imagePlacement: placement
        ))
        .environment(\.colorScheme, colorScheme)
        .frame(width: 240)
        return try #require(ImageRenderer(content: placeholder).cgImage)
    }

    let illustration = DBImageModel(systemImage: "sparkles")
    let top = try render(.top, image: illustration)
    let bottom = try render(.bottom, image: illustration)
    let textOnly = try render(.bottom, image: nil)

    #expect(top.size == bottom.size)
    #expect(try top.pngData() != bottom.pngData())
    #expect(textOnly.size.height < bottom.size.height)
}

@MainActor
@Test(arguments: [ColorScheme.light, .dark])
func systemImageGradientPreservesThePlaceholderLayout(colorScheme: ColorScheme) throws {
    func render(image: DBImageModel, animated: Bool) throws -> CGImage {
        let placeholder = DBPlaceholder(model: .init(
            title: "Powered by",
            title2: "Apple Intelligence",
            image: image,
            imagePlacement: .bottom,
            animatesSystemImage: animated
        ))
        .environment(\.colorScheme, colorScheme)
        .frame(width: 240)
        return try #require(ImageRenderer(content: placeholder).cgImage)
    }

    let symbol = DBImageModel(systemImage: "apple.intelligence")
    let solid = try render(image: symbol, animated: false)
    let gradient = try render(image: symbol, animated: true)

    #expect(solid.size == gradient.size)
    #expect(try solid.pngData() != gradient.pngData())

    func titlesAndBackground(_ image: CGImage) throws -> Data {
        let pixels = image
        let region = CGRect(x: 0, y: 0, width: pixels.width, height: 45)
        let cropped = try #require(pixels.cropping(to: region))
        return try cropped.pngData()
    }
    #expect(try titlesAndBackground(solid) == titlesAndBackground(gradient))

    let bundledImage = DBImageModel(imageName: "devbro_bird", systemImage: "apple.intelligence")
    let original = try render(image: bundledImage, animated: false)
    let withAnimationFlag = try render(image: bundledImage, animated: true)
    #expect(try original.pngData() == withAnimationFlag.pngData())
}
