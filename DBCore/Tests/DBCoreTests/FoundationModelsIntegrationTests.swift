import Foundation
import FoundationModels
import Testing
@testable import DBCore

@Suite(.serialized, .enabled(if: SystemLanguageModel.default.isAvailable, "Requires an available on-device model."))
struct FoundationModelsIntegrationTests {
    @Test func structuredAnalysisAndEndToEndGeneration() async throws {
        let model = FoundationModelsExecution()
        try model.checkAvailability()
        let text = "Explain the difference between a struct and a class in Swift for an iOS developer."
        let analysis = try await model.analyze(text, catalogDescription: IntelligenceCatalog.standard.analyzerDescription)
        #expect(analysis.disposition == .ready)
        #expect(analysis.domain == .softwareEngineering)
        #expect(analysis.developerExpert == .iOS)
        #expect(analysis.language == .swift)
        #expect(analysis.action == .think)
        #expect(analysis.task?.isEmpty == false)

        let response = try await BroIntelligenceCore().generate(text)
        #expect(!response.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }

    @Test func dynamicProfileInvokesToolAndReceivesItsOutput() async throws {
        let events = ToolEventRecorder()
        let model = FoundationModelsExecution(observeToolEvent: { await events.append($0) })
        let tool = GlossaryTool()
        var catalog = IntelligenceCatalog.standard
        catalog.registeredTools = [tool]
        catalog.toolBindings = [.init(
            capability: .externalRetrieval, specialist: .developer(.iOS), action: .think, toolName: tool.name
        )]
        let core = BroIntelligenceCore(orchestrator: .init(model: model, catalog: catalog))
        let request = IntelligenceRequest(
            "Use lookupDevBroGlossary to retrieve the local glossary value for the term sample. Quote the value verbatim.",
            route: .init(specialist: .developer(.iOS), action: .think, requiredCapabilities: [.externalRetrieval])
        )
        let response = try await core.generate(request)

        let observed = await events.observed
        #expect(observed.prefix(2).elementsEqual([.registered([tool.name]), .selected([tool.name])]))
        let callID = try #require(observed.compactMap { event -> String? in
            guard case .invoked(let name, let callID) = event, name == tool.name else { return nil }
            return callID
        }.first)
        #expect(observed.contains(.returned(name: tool.name, callID: callID)))
        #expect(response.localizedCaseInsensitiveContains("Blue Cedar"))
    }

    @Test func explicitProfileRetainsConversationHistory() async throws {
        let core = BroIntelligenceCore(profile: DeveloperProfile())
        _ = try await core.generate("Remember that the variable name for this conversation is alpineCount. Say OK.")
        let response = try await core.generate("Repeat the variable name I gave you in the previous message.")
        #expect(response.contains("alpineCount"))
    }
}

private actor ToolEventRecorder {
    private(set) var observed: [FoundationModelsExecution.ToolEvent] = []

    func append(_ event: FoundationModelsExecution.ToolEvent) {
        observed.append(event)
    }
}
