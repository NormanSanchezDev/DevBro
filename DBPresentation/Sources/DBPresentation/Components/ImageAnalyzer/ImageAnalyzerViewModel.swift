//
//  ImageAnalyzerViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

import Foundation
import Observation
import PhotosUI
import DBCore
import SwiftUI

@MainActor
@Observable
public final class ImageAnalyzerViewModel {

    public var selectedItem: PhotosPickerItem?
    public var imageData: Data?

    public var prompt: String = """
    Analyze this image and describe its content.
    """

    public private(set) var analysis: String = ""
    public private(set) var isAnalyzing = false
    public private(set) var errorMessage: String?

    private let analyzer: ImageAnalyzer

    public init(
        analyzer: ImageAnalyzer = ImageAnalyzer()
    ) {
        self.analyzer = analyzer
    }

    public func loadImage(
        from item: PhotosPickerItem?
    ) async {

        guard let item else {
            imageData = nil
            analysis = ""
            return
        }

        do {
            imageData = try await item.loadTransferable(
                type: Data.self
            )

            analysis = ""
            errorMessage = nil

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func analyze() async {

        guard let imageData else {
            errorMessage = "Please select an image."
            return
        }

        isAnalyzing = true
        errorMessage = nil
        analysis = ""

        defer {
            isAnalyzing = false
        }

        do {
            analysis = try await analyzer.analyze(
                imageData: imageData,
                prompt: prompt
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
