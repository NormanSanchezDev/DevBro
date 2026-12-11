# Choosing an intelligence route

Decide how the core chooses a specialist and whether it preserves conversation history.

## Overview

Create a default ``BroIntelligenceCore`` to route each request independently. Pass a string when the core should determine the specialist and action from the prompt. Supply an ``IntelligenceRequest/Route`` when the feature already knows how to route the task.

```swift
import DBCore

func compareAndroidArchitectures() async throws -> String {
    let request = IntelligenceRequest(
        "Compare MVVM and MVI for a modular Android app.",
        route: .init(
            specialist: .developer(.android),
            action: .brainstorm,
            language: .kotlin
        )
    )
    return try await BroIntelligenceCore().generate(request)
}
```

An explicit route skips model-based analysis. Both routed paths create a fresh specialist session for each request. When a feature needs conversation continuity, initialize a core with a fixed profile and pass strings to that instance. Its session preserves a transcript and reports ``IntelligenceError/concurrentRequests`` if a second string call overlaps the first. Typed requests still use independent routed sessions.

Handle model availability separately from errors caused by the input. The inferred path can ask for more information. Either routed path can reject a capability that the selected configuration cannot provide. [Foundation Models](https://developer.apple.com/documentation/foundationmodels)

## See Also

- ``IntelligenceCapability``
- ``IntelligenceError``
