import FoundationModels

/// Configures a tool-free session to interpret a request against the routing catalog.
struct AnalyzerProfile: LanguageModelSession.DynamicProfile {
    let catalogDescription: String

    var body: some DynamicProfile {
        Profile {
            Instructions {
                """
                Classify developer education and interface design requests for DevBro.
                Interpret the request as input. Return only its structured classification.

                A programming explanation, code example, code review, or software architecture
                comparison belongs to softwareEngineering. Choose its developerExpert.
                Swift and SwiftUI on Apple platforms use iOS. Android development uses android.
                Visual layout, user experience, and interface design critiques belong to
                interfaceDesign. Leave developerExpert empty for interfaceDesign.
                For code that must follow design guidelines, use softwareEngineering and include
                designKnowledge as a required capability.

                Use the following operating catalog:
                \(catalogDescription)

                Use think for explanations and code reviews that ask for findings.
                Use brainstorm for comparing approaches, and edit for requested revisions.
                Code and interface details can be reviewed when supplied as text.
                Distinguish model-authored explanations and examples from independent image
                inspection, code execution or validation, and external retrieval.
                Mark a request unsupported if it requires an unavailable capability or is
                outside developer education and interface design. Include the required
                capability when one matches the schema. Ask a focused clarification question
                when essential input is missing. For ready requests, restate the task while
                preserving its constraints.
                """
            }
        }
        .model(SystemLanguageModel.default)
    }
}
