import Foundation

/// Validates a request, resolves its route, and coordinates one specialist response.
///
/// Explicit routes go straight to catalog validation. Free-form requests first
/// pass through structured analysis. Inferred routes carry the normalized task
/// alongside the original user text, which preserves code samples and constraints.
struct BroOrchestrator: Sendable {
    let model: any IntelligenceModelExecution
    let catalog: IntelligenceCatalog

    func execute(_ request: IntelligenceRequest) async throws -> String {
        try Task.checkCancellation()
        guard !request.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw IntelligenceError.emptyRequest
        }

        if let route = request.route {
            let configuration = try catalog.resolve(route)
            try model.checkAvailability()
            return try await generate(request.text, task: nil, configuration: configuration)
        }

        try model.checkAvailability()
        let analysis = try await model.analyze(request.text, catalogDescription: catalog.analyzerDescription)
        try Task.checkCancellation()
        let (route, task) = try resolve(analysis)
        let configuration = try catalog.resolve(route)
        return try await generate(request.text, task: task, configuration: configuration)
    }

    func generateOnboardingQuestions(language: String) async throws -> [GeneratedAssessmentQuestion] {
        try Task.checkCancellation()
        try model.checkAvailability()
        let questions = try await model.generateOnboardingQuestions(language: language)
        try Task.checkCancellation()
        return questions
    }

    private func resolve(_ analysis: RequestAnalysis) throws -> (IntelligenceRequest.Route, String) {
        switch analysis.disposition {
        case .needsInformation, .unsupported:
            guard let reason = analysis.reason?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !reason.isEmpty else {
                throw IntelligenceError.invalidAnalysis
            }
            if analysis.disposition == .needsInformation {
                throw IntelligenceError.needsInformation(reason)
            }
            throw IntelligenceError.unsupportedRequest(reason)
        case .ready:
            guard let domain = analysis.domain, let action = analysis.action,
                  let task = analysis.task?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !task.isEmpty else {
                throw IntelligenceError.invalidAnalysis
            }
            let specialist: IntelligenceSpecialist
            switch (domain, analysis.developerExpert) {
            case (.softwareEngineering, .some(let expert)): specialist = .developer(expert)
            case (.interfaceDesign, nil): specialist = .designer
            default: throw IntelligenceError.invalidAnalysis
            }
            return (
                .init(
                    specialist: specialist,
                    action: action,
                    language: analysis.language,
                    requiredCapabilities: analysis.requiredCapabilities
                ),
                task
            )
        }
    }

    private func generate(
        _ text: String, task: String?, configuration: SpecialistConfiguration
    ) async throws -> String {
        try Task.checkCancellation()
        let result = try await model.generate(text, task: task, configuration: configuration)
        try Task.checkCancellation()
        return result
    }
}
