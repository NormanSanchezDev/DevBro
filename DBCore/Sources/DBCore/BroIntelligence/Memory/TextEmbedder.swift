//
//  TextEmbedder.swift
//  DBCore
//
//  Created by Norman Sánchez on 13/12/26.
//

import NaturalLanguage

/// Computes on-device vectors for semantic search. One model covers the languages written
/// in the Latin alphabet, so English and Spanish texts can be compared.
///
/// ## Example
///
/// ```swift
/// let embedder = TextEmbedder()
/// if let vector = await embedder.vector(for: "How do actors work?") {
///     print(vector.count)
/// }
/// ```
public actor TextEmbedder {
    private var model: NLContextualEmbedding?
    private var requestedAssets = false
    private var failedToLoad = false

    /// Creates an embedder. The model loads with the first text.
    public init() {}

    /// The mean of the token vectors of a text.
    ///
    /// - Parameter text: The text to represent.
    /// - Returns: The vector, or `nil` when the text is empty or the model's assets are
    ///   not on the device yet. Missing assets start downloading in the background.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let vector = await embedder.vector(for: "Unit testing")
    /// ```
    public func vector(for text: String) async -> [Float]? {
        guard !text.isEmpty, let model = await loadedModel(),
              let result = try? model.embeddingResult(for: text, language: nil) else { return nil }
        var sum = [Double](repeating: 0, count: model.dimension)
        var count = 0
        result.enumerateTokenVectors(in: text.startIndex..<text.endIndex) { vector, _ in
            for index in vector.indices where index < sum.count {
                sum[index] += vector[index]
            }
            count += 1
            return true
        }
        guard count > 0 else { return nil }
        return sum.map { Float($0 / Double(count)) }
    }

    /// Downloading the assets can take minutes, so it never delays the caller: the text
    /// that triggers it gets no vector. A model that fails to load is not tried again.
    private func loadedModel() -> NLContextualEmbedding? {
        if let model { return model }
        guard !failedToLoad, let candidate = NLContextualEmbedding(script: .latin) else { return nil }
        guard candidate.hasAvailableAssets else {
            requestAssets()
            return nil
        }
        guard (try? candidate.load()) != nil else {
            failedToLoad = true
            return nil
        }
        model = candidate
        return candidate
    }

    private func requestAssets() {
        guard !requestedAssets else { return }
        requestedAssets = true
        Task.detached(priority: .utility) {
            _ = try? await NLContextualEmbedding(script: .latin)?.requestAssets()
        }
    }
}
