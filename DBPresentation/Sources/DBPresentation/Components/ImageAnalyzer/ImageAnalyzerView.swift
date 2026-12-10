//
//  ImageAnalyzerView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI
import PhotosUI
import ImageIO
import DBDesignSystem

public struct ImageAnalyzerView: View {

    @State private var viewModel = ImageAnalyzerViewModel()

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    imagePreview
                    photoPicker
                    promptEditor
                    analyzeButton
                    analysisResult
                }
                .padding()
            }
            .scrollDismissesKeyboard(.automatic)
            .navigationTitle("Image Analyzer")
            .task(id: viewModel.selectedItem) {
                await viewModel.loadImage(
                    from: viewModel.selectedItem
                )
            }
        }
    }

    // MARK: - Image Preview

    @ViewBuilder
    private var imagePreview: some View {
        if let data = viewModel.imageData,
           let image = makeImage(from: data) {

            Image(
                decorative: image,
                scale: 1
            )
            .resizable()
            .scaledToFit()
            .clipShape(
                RoundedRectangle(cornerRadius: 20)
            )

        } else {
            ContentUnavailableView(
                "No Image Selected",
                systemImage: "photo",
                description: Text(
                    "Choose an image from your photo library."
                )
            )
        }
    }

    // MARK: - Photos Picker

    private var photoPicker: some View {
        PhotosPicker(
            selection: $viewModel.selectedItem,
            matching: .images
        ) {
            Label(
                "Choose Image",
                systemImage: "photo.on.rectangle"
            )
        }
        .buttonStyle(.glass)
    }

    // MARK: - Prompt Editor

    private var promptEditor: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("Instructions")
                .font(.headline)

            TextEditor(text: $viewModel.prompt)
                .frame(minHeight: 120)
                .padding(8)
                .glassEffect(
                    .regular,
                    in: RoundedRectangle(cornerRadius: 16)
                )
        }
    }

    // MARK: - Analyze Button

    private var analyzeButton: some View {
        Button {
            Task {
                await viewModel.analyze()
            }
        } label: {
            HStack {
                if viewModel.isAnalyzing {
                    ProgressView()
                } else {
                    Image(systemName: "sparkles")
                }

                Text(
                    viewModel.isAnalyzing
                    ? "Analyzing..."
                    : "Analyze Image"
                )
            }
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .buttonStyle(.glassProminent)
        .disabled(
            viewModel.imageData == nil ||
            viewModel.isAnalyzing
        )
    }

    // MARK: - Analysis Result

    @ViewBuilder
    private var analysisResult: some View {
        if !viewModel.analysis.isEmpty {
            VStack(alignment: .leading, spacing: 16) {

                CodeVisualizer(code: viewModel.analysis)
            }
            .padding()
            .glassEffect(
                .regular,
                in: RoundedRectangle(cornerRadius: 20)
            )
        }

        if let error = viewModel.errorMessage {
            Text(error)
                .foregroundStyle(.red)
        }
    }

    // MARK: - Image Decoding

    private func makeImage(
        from data: Data
    ) -> CGImage? {

        guard
            let source = CGImageSourceCreateWithData(
                data as CFData,
                nil
            )
        else {
            return nil
        }

        return CGImageSourceCreateImageAtIndex(
            source,
            0,
            nil
        )
    }
}

#Preview {
    ImageAnalyzerView()
}
