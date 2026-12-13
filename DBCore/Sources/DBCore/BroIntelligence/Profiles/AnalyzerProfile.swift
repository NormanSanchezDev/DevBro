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
                capability when one matches the schema. For ready requests, restate the task
                while preserving its constraints.

                Almost every request is ready. A question about what a programming term is or
                how it works is ready, even when the term has other meanings outside software:
                use think, iOS when Swift or no platform is mentioned, and no capability.
                A greeting is ready: the task is to greet back and offer help.
                Use needsInformation only when the request refers to code, a design or a file
                that was not supplied.
                Write the reason as a short message to the person, in the language of the
                request. Never describe the classification or name capabilities in it.
                """
            }
        }
        .model(SystemLanguageModel.default)
    }
}
