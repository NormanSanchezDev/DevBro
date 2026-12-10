//
//  ImageAnalizer.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

//
//  ImageAnalyzer.swift
//  DBCore
//

import Foundation
import FoundationModels
import Vision
import ImageIO

public struct ImageAnalyzer: Sendable {

    public init() {}

    public func analyze(
        imageData: Data,
        prompt: String
    ) async throws -> String {

        // MARK: - Decode Image

        guard
            let source = CGImageSourceCreateWithData(
                imageData as CFData,
                nil
            ),
            let image = CGImageSourceCreateImageAtIndex(
                source,
                0,
                nil
            )
        else {
            throw ImageAnalyzerError.invalidImage
        }

        // MARK: - Vision

        let request = RecognizeTextRequest()

        let observations = try await request.perform(
            on: image
        )

        let extractedText = observations
            .map(\.transcript)
            .joined(separator: "\n")

        // MARK: - Foundation Models

        let session = LanguageModelSession(
            instructions: """
            You are an intelligent image analysis assistant.

            Analyze the information extracted from an image.

            Do not invent details that are not supported
            by the provided information.
            """
        )

        let response = try await session.respond(
            to: """
            User instructions:
            \(prompt)

            Extracted image text:
            \(extractedText)
            """
        )

        return response.content
    }
}
