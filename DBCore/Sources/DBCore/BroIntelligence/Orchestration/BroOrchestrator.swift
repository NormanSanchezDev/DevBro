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

    /// Answers a message that continues a conversation. The analyzer sees an excerpt of it,
    /// so that "show me an example of that" routes to the right specialist.
    func reply(to message: String, context: ConversationContext) async throws -> String {
        try Task.checkCancellation()
        guard !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw IntelligenceError.emptyRequest
        }
        try model.checkAvailability()
        let analysis = try await model.analyze(
            analysisInput(message, context: context), catalogDescription: catalog.analyzerDescription
        )
        try Task.checkCancellation()
        let (configuration, task) = try conversationPlan(analysis)
        let answer = try await model.converse(
            message, task: task, configuration: configuration, context: context
        )
        try Task.checkCancellation()
        return answer
    }

    /// A conversation never dead ends on the classification: a missing detail, a request out
    /// of scope or an incoherent analysis still get a reply in the person's language.
    private func conversationPlan(_ analysis: RequestAnalysis) throws -> (SpecialistConfiguration, String?) {
        let guide = IntelligenceRequest.Route(specialist: .developer(.iOS), action: .think)
        let clarify = "Ask one short question to get what is missing before answering."
        let decline = """
            Do not fulfil this request. Say briefly that you only help with software development
            and interface design, and offer help with those.
            """
        switch analysis.disposition {
        case .needsInformation:
            return (try catalog.resolve(guide), clarify)
        case .unsupported:
            return (try catalog.resolve(guide), decline)
        case .ready:
            do {
                let (route, task) = try resolve(analysis)
                return (try catalog.resolve(route), task)
            } catch IntelligenceError.invalidAnalysis {
                return (try catalog.resolve(guide), nil)
            } catch IntelligenceError.unsupportedCapability {
                return (try catalog.resolve(guide), decline)
            }
        }
    }

    func summarize(_ transcript: String) async throws -> String {
        try Task.checkCancellation()
        try model.checkAvailability()
        return try await model.summarize(transcript)
    }

    func extractMemory(_ exchange: String) async throws -> MemoryExtraction {
        try Task.checkCancellation()
        try model.checkAvailability()
        return try await model.extractMemory(exchange)
    }

    private func analysisInput(_ message: String, context: ConversationContext) -> String {
        let recent = context.turns.suffix(2).map { turn in
            "\(turn.speaker == .user ? "Person" : "DevBro"): \(turn.text.prefix(300))"
        }
        let earlier = [context.summary].compactMap { $0 } + recent
        guard !earlier.isEmpty else { return message }
        return """
            Earlier in this conversation:
            \(earlier.joined(separator: "\n"))

            Current request:
            \(message)
            """
    }

    func explainAssessment(_ summary: String, language: String) async throws -> String {
        try Task.checkCancellation()
        try model.checkAvailability()
        let explanation = try await model.explainAssessment(summary, language: language)
        try Task.checkCancellation()
        return explanation
    }

    func teach(_ brief: LessonBrief) async throws -> TeacherLesson {
        try Task.checkCancellation()
        try model.checkAvailability()
        let lesson = try await model.teach(brief)
        try Task.checkCancellation()
        return lesson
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
