/// The model operations needed by orchestration, replaceable in deterministic tests.
protocol IntelligenceModelExecution: Sendable {
    func checkAvailability() throws
    func explainAssessment(_ summary: String, language: String) async throws -> String
    func analyze(_ text: String, catalogDescription: String) async throws -> RequestAnalysis
    func generate(
        _ text: String, task: String?, configuration: SpecialistConfiguration
    ) async throws -> String
}
