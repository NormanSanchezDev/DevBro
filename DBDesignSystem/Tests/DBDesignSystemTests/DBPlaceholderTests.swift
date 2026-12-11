import SwiftUI
import Testing
import UIKit
@testable import DBDesignSystem

@MainActor
@Test(arguments: [ColorScheme.light, .dark])
func placeholderRendersItsImageAboveOrBelowTheSameText(colorScheme: ColorScheme) throws {
    func render(_ placement: DBPlaceholderImagePlacement, image: DBImageModel?) throws -> UIImage {
        let placeholder = DBPlaceholder(model: .init(
            title: "Powered by",
            title2: "Apple Intelligence",
            description: "On-device assistance",
            image: image,
            imagePlacement: placement
        ))
        .environment(\.colorScheme, colorScheme)
        .frame(width: 240)
        return try #require(ImageRenderer(content: placeholder).uiImage)
    }

    let illustration = DBImageModel(systemImage: "sparkles")
    let top = try render(.top, image: illustration)
    let bottom = try render(.bottom, image: illustration)
    let textOnly = try render(.bottom, image: nil)

    #expect(top.size == bottom.size)
    #expect(top.pngData() != bottom.pngData())
    #expect(textOnly.size.height < bottom.size.height)
}

@MainActor
@Test(arguments: [ColorScheme.light, .dark])
func systemImageGradientPreservesThePlaceholderLayout(colorScheme: ColorScheme) throws {
    func render(image: DBImageModel, animated: Bool) throws -> UIImage {
        let placeholder = DBPlaceholder(model: .init(
            title: "Powered by",
            title2: "Apple Intelligence",
            image: image,
            imagePlacement: .bottom,
            animatesSystemImage: animated
        ))
        .environment(\.colorScheme, colorScheme)
        .frame(width: 240)
        return try #require(ImageRenderer(content: placeholder).uiImage)
    }

    let symbol = DBImageModel(systemImage: "apple.intelligence")
    let solid = try render(image: symbol, animated: false)
    let gradient = try render(image: symbol, animated: true)

    #expect(solid.size == gradient.size)
    #expect(solid.pngData() != gradient.pngData())

    func titlesAndBackground(_ image: UIImage) throws -> Data {
        let pixels = try #require(image.cgImage)
        let region = CGRect(x: 0, y: 0, width: pixels.width, height: 45)
        let cropped = try #require(pixels.cropping(to: region))
        return try #require(UIImage(cgImage: cropped).pngData())
    }
    #expect(try titlesAndBackground(solid) == titlesAndBackground(gradient))

    let bundledImage = DBImageModel(imageName: "devbro_bird", systemImage: "apple.intelligence")
    let original = try render(image: bundledImage, animated: false)
    let withAnimationFlag = try render(image: bundledImage, animated: true)
    #expect(original.pngData() == withAnimationFlag.pngData())
}
