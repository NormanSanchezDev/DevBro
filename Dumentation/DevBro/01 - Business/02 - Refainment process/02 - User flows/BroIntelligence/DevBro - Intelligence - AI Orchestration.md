---
title: AI Orchestration
description:
type:
  - Documentation
status:
  - DOING
project:
  - DevBro
module: DBCore
created_at: 2026-12-10
platform:
  - Multiplatform
tags:
  - business
  - business/documentation
  - business/user-flows
---
# **DevBro — Intelligence Architecture & AI Orchestration**

**Architecture Specification · Foundation Models · Swift 6 · iOS 26+**

## **00. Context & Objective**

DevBro is an educational platform designed to help developers learn, explore, understand, and improve their software engineering skills.

Its AI capabilities are powered by Apple’s **Foundation Models framework**.

The objective is to establish a modular, extensible, and maintainable AI architecture capable of interpreting user requests, identifying the appropriate expertise, selecting available capabilities, executing tasks, and returning meaningful results.

The architecture must follow DevBro’s philosophy:

**Confidence Through Curiosity.**

The system should encourage technical exploration, prioritize correctness, acknowledge uncertainty, and provide understandable explanations.

### **Architectural principles**

The implementation must follow:

- SOLID principles, particularly Single Responsibility and Dependency Inversion.
- Separation of concerns.
- Protocol-oriented programming where appropriate.
- Composition over inheritance.
- Swift 6 Strict Concurrency.
- Native Foundation Models APIs.
- Type safety and structured generation.
- Dependency injection.
- Testability and deterministic orchestration.
- Extensibility without unnecessary abstractions.

**Important:** DevBro already contains foundational implementations. Inspect and reuse them before introducing new components.

Do not rewrite existing implementations without a concrete technical justification.

---

# **01. Architectural Overview**

DevBro Intelligence is organized into five conceptual layers.

|**Layer**|**Responsibility**|
|---|---|
|Intelligence|Public entry point for AI requests|
|Orchestration|Request analysis, routing, execution, and result coordination|
|Profiles|Model identity, expertise, and behavioral configuration|
|Actions|Requested operation or behavioral intent|
|Tools|Executable capabilities available to the model|

The architecture must distinguish between **model configuration, task intent, tool execution, and orchestration**.

These concepts must not be treated as interchangeable.

## **1.1 Core components**

### **BroIntelligenceCore**

The primary entry point for AI requests.

Responsibilities:

- Receive requests from DevBro features.
- Forward requests to `BroOrchestrator`.
- Return responses to callers.
- Expose a simple, stable public API.
- Support asynchronous operations.
- Propagate meaningful errors.

It must not:

- Contain business logic for individual features.
- Hardcode developer specializations.
- Select profiles manually.
- Implement tool functionality.
- Contain complex prompt-routing rules.

### **BroOrchestrator**

Responsible for coordinating the AI execution workflow.

Responsibilities:

- Receive requests from `BroIntelligenceCore`.
- Invoke request analysis when necessary.
- Determine the appropriate execution strategy.
- Resolve compatible profiles.
- Resolve available tools.
- Apply requested actions.
- Configure Foundation Models sessions.
- Execute the selected operation.
- Return results through `BroIntelligenceCore`.

The orchestrator must remain independent of individual feature implementations.

It must support adding new profiles and tools without requiring extensive modifications to its internal logic.

### **AnalyzerProfile**

A specialized model configuration responsible for understanding incoming requests.

Its purpose is to provide the model with the identity and analytical context required to interpret developer-related tasks.

The analyzer should help identify:

- User intent.
- Required expertise.
- Relevant programming language.
- Requested action.
- Required capabilities.
- Ambiguous or missing information.

The analyzer does not execute the final task.

The analyzer must not directly instantiate tools or concrete profiles.

Instead, it produces a structured analysis that the orchestrator can validate and use for routing.

### **DeveloperProfile**

Represents a software engineering specialist.

Examples:

- iOS Developer.
- Android Developer.
- Backend Developer.
- Frontend Developer.
- AI Engineer.
- Data Science Engineer.

Its responsibility is to establish the model’s identity, specialization, and technical expectations.

It must not contain feature-specific workflows or orchestration logic.

### **DesignerProfile**

Represents a design specialist.

Potential specializations include:

- UI Design.
- UX Design.
- Human Interface Guidelines.
- Design Systems.
- Accessibility.
- Mobile Interface Design.

The profile provides design expertise and behavioral context.

It must not execute image processing or code generation directly.

Those capabilities belong to tools or the underlying model, depending on the operation.

### **Tools**

Tools provide executable capabilities to Foundation Models.

Examples:

- `CoderTool`
- `CodeAnalysisTool`
- `DesignTool`
- `ImageAnalysisTool`
- `CodeValidationTool`

Each tool must have one clearly defined responsibility.

Tools must expose explicit input and output contracts.

Tools must not contain agent orchestration logic.

**Important distinction:** A tool that only returns instructions for the language model is not equivalent to a tool that independently retrieves, validates, transforms, or executes something.

Evaluate existing tools according to their actual behavior.

Do not introduce external services, compilers, or unsupported capabilities without explicit requirements.

---

# **02. Existing Foundation Models Architecture**

The project already contains foundational components.

These must be inspected before implementation.

## **2.1 DeveloperProfile**

The existing profile follows Apple’s dynamic profile model.

```swift
import FoundationModels

public struct DeveloperProfile: LanguageModelSession.DynamicProfile {

    let developerExpert: DeveloperExpert

    public init(developerExpert: DeveloperExpert = .iOS) {
        self.developerExpert = developerExpert
    }

    public var body: some DynamicProfile {
        Profile {
            Instructions {
                """
                You are a senior \(developerExpert.rawValue) software engineer.

                You have extensive knowledge of software development,
                architecture, programming principles, and best practices.

                Your expertise is focused on \(developerExpert.rawValue)
                technologies and their ecosystem.

                You prioritize technical accuracy, maintainability,
                and modern development practices.
                """
            }
        }
    }
}
```

This implementation establishes the architectural pattern for specialized profiles.

Profiles should remain lightweight, focused, and reusable.

## **2.2 DeveloperExpert**

The project contains a `DeveloperExpert` type representing developer specializations.

Preserve and reuse the existing type.

Do not introduce a second enumeration containing equivalent specializations.

Inspect its cases, raw values, visibility, and concurrency compatibility before modifying it.

## **2.3 ProgrammingLanguage**

The project contains a `ProgrammingLanguage` type.

Its purpose is to represent supported programming languages.

Examples include:

- Swift.
- Kotlin.
- Java.
- Python.
- JavaScript.
- PHP.
- C.

Preserve existing definitions.

Do not assume the list is exhaustive.

Avoid duplicating programming language definitions inside individual tools.

## **2.4 ProfileActions**

The project currently defines:

```swift
public enum ProfileActions: String, CaseIterable, Sendable {
    case edit
    case create
    case update
    case think
    case brainstorm
    case recognize
}
```

Each action provides an `instruction` describing the expected behavior.

### **Architectural evaluation**

Evaluate whether `ProfileActions` should remain a shared enum or evolve into a more extensible action abstraction.

Consider:

1. Reusability across different profiles.
2. Separation between domain-specific and generic actions.
3. Compatibility with structured request analysis.
4. Avoiding redundant instructions.
5. Type safety.
6. Maintainability.

For example:

```text
DeveloperProfile + create
DeveloperProfile + edit
DeveloperProfile + think

DesignerProfile + create
DesignerProfile + recognize
DesignerProfile + brainstorm

AnalyzerProfile + recognize
AnalyzerProfile + think
```

The selected action should describe **what operation is requested**.

The selected profile should describe **who performs it**.

The selected tool should describe **what executable capability is available**.

Do not turn `ProfileActions` into an agent.

Do not treat an action as a tool.

If the existing enum is sufficient, retain it.

Avoid unnecessary abstractions.

## **2.5 CoderTool**

The project already contains a `CoderTool` conforming to the Foundation Models `Tool` protocol.

Its current implementation accepts:

- A programming language.
- A description of the requested implementation.

It currently returns contextual instructions rather than retrieving or independently generating code.

Evaluate whether this behavior matches its declared responsibility.

Preserve the existing implementation until a concrete improvement is justified.

Do not assume that registering a tool guarantees its invocation.

---

# **03. Request User Flow**

## **3.1 User story**

**Given** a user interacting with a DevBro feature,

**When** the user submits a request requiring AI assistance,

**Then** DevBro forwards the request to `BroIntelligenceCore`.

**And** the intelligence layer delegates the request to `BroOrchestrator`.

**And** the orchestrator analyzes the request and identifies the appropriate execution configuration.

**And** the selected Foundation Models session processes the request using the relevant profile, action, and available tools.

**Then** DevBro returns the result to the requesting feature.

## **3.2 Sequence diagram**

```mermaid
sequenceDiagram
    autonumber

    actor User
    participant DevBro as DevBro Feature
    participant Core as BroIntelligenceCore
    participant Orchestrator as BroOrchestrator
    participant Analyzer as AnalyzerProfile Session
    participant Registry as Profile & Tool Registry
    participant Specialist as Specialist Profile Session
    participant Tool as Selected Tool

    User->>DevBro: Submit request

    DevBro->>Core: generate(request)

    Core->>Orchestrator: execute(request)

    Orchestrator->>Analyzer: Analyze request

    Analyzer-->>Orchestrator: Structured RequestAnalysis

    Orchestrator->>Orchestrator: Validate analysis and routing

    Orchestrator->>Registry: Resolve profile and tools

    Registry-->>Orchestrator: Compatible configuration

    Orchestrator->>Specialist: Execute request with profile and action

    opt Model invokes a tool
        Specialist->>Tool: call(arguments)
        Tool-->>Specialist: Tool result
    end

    Specialist-->>Orchestrator: Generated response

    Orchestrator-->>Core: Execution result

    Core-->>DevBro: Response

    DevBro-->>User: Display result
```

### **Important**

The analyzer does not directly create agents.

The analyzer produces a recommendation.

The orchestrator validates that recommendation and resolves the appropriate components.

Tool invocation is controlled by the Foundation Models execution process and is not guaranteed simply because a tool is registered.

---

# **04. Request Analysis**

The request analysis stage must transform an incoming request into structured information.

Avoid relying on unstructured text parsing for routing decisions.

Use Foundation Models structured generation where supported.

## **4.1 Example**

User request:

Create a reusable SwiftUI button using Apple’s Human Interface Guidelines.

Expected analysis:

```json
{
  "intent": "create",
  "expertise": "iOS",
  "programmingLanguage": "Swift",
  "requiresCode": true,
  "requiresDesignKnowledge": true,
  "task": "Create a reusable SwiftUI button following Apple's Human Interface Guidelines."
}
```

This is a conceptual representation.

The final schema must use the existing project types wherever appropriate.

## **4.2 RequestAnalysis**

Design a strongly typed representation for the analysis result.

It should support:

- Requested action.
- Required expertise.
- Programming language, when relevant.
- Normalized task.
- Required capabilities.
- Missing information.
- Unsupported requests.

Use `@Generable` and `@Guide` where appropriate and supported.

Ensure compatibility with the actual Foundation Models SDK.

Do not assume every existing Swift enum can be used directly as a generated schema without validating its conformance and supported cases.

## **4.3 Analysis responsibilities**

The analyzer should answer:

1. What is the user requesting?
2. Which specialization is most appropriate?
3. What action is required?
4. Which capabilities could be useful?
5. Is the request sufficiently clear?
6. Can the available system execute the request?

The analyzer must not invent tools, profiles, or capabilities that are not registered.

The orchestrator must validate analyzer output against the available registry.

---

# **05. Profile Architecture**

Profiles represent specialized model configurations.

They must follow the existing `LanguageModelSession.DynamicProfile` approach.

## **5.1 Profile responsibilities**

A profile should define:

- Professional identity.
- Domain expertise.
- Expected technical standards.
- Relevant behavioral context.

A profile should not define:

- Feature-specific business workflows.
- Orchestration rules.
- Tool execution implementations.
- UI navigation.
- Request routing.

## **5.2 Initial profiles**

The initial architecture should consider:

```text
Profiles/
├── AnalyzerProfile.swift
├── DeveloperProfile.swift
└── DesignerProfile.swift
```

Additional profiles may be introduced when required by concrete functionality.

Avoid creating profiles for every possible action.

For example, do not create separate profiles for:

```text
CreateCodeProfile
EditCodeProfile
UpdateCodeProfile
AnalyzeCodeProfile
```

Instead, compose a developer profile with an appropriate action.

## **5.3 Profile composition**

Conceptually:

```text
DeveloperProfile
    +
ProfileActions.create
    +
CoderTool
    =
Configured execution session
```

The implementation must preserve independent responsibilities.

Do not hardcode `CoderTool` inside `DeveloperProfile` unless there is a documented architectural reason.

Prefer an external composition mechanism that supports dynamic session configuration.

---

# **06. Tool Architecture**

Tools are reusable capabilities.

Each tool must conform to the appropriate Foundation Models contracts.

## **6.1 Tool requirements**

Every tool must:

- Declare a meaningful name.
- Provide an accurate description.
- Define structured arguments.
- Validate inputs when necessary.
- Execute its documented responsibility.
- Return a meaningful result.
- Propagate or handle errors appropriately.

## **6.2 Tool selection**

The orchestrator should resolve tools based on:

- The analyzed request.
- The selected profile.
- The requested action.
- Registered capabilities.
- Execution constraints.

Do not assume that all tools should be available to every profile.

## **6.3 Tool execution**

Foundation Models may decide whether to invoke a registered tool.

The system must distinguish:

- A tool being registered.
- A tool being selected as available.
- A tool actually being invoked.
- A tool successfully returning a result.

These are separate events.

Provide an appropriate strategy for testing and observing tool invocations.

---

# **07. BroIntelligenceCore**

`BroIntelligenceCore` is the public-facing intelligence entry point.

The intended developer experience should be simple.

Example:

```swift
let intelligence = BroIntelligenceCore()

let response = try await intelligence.generate(
    "Explain the difference between a struct and a class in Swift."
)
```

This represents the desired high-level API, not an assumption that the current implementation already supports it.

The core should delegate execution to the orchestrator.

It must not contain routing rules or profile-specific logic.

## **7.1 Responsibilities**

- Receive requests.
- Delegate execution.
- Return results.
- Expose a stable interface.
- Support asynchronous execution.
- Preserve Swift concurrency safety.

## **7.2 API evolution**

The architecture should allow future support for:

- Text generation.
- Structured generation.
- Streaming responses.
- Conversation context.
- Request cancellation.
- Execution diagnostics.

Do not implement all capabilities prematurely.

Start with the smallest reliable implementation.

---

# **08. BroOrchestrator**

`BroOrchestrator` coordinates the request lifecycle.

Its responsibilities include:

1. Receive a request.
2. Determine whether analysis is necessary.
3. Obtain structured analysis.
4. Validate the requested capabilities.
5. Resolve the appropriate profile.
6. Resolve compatible tools.
7. Apply the requested action.
8. Configure a Foundation Models session.
9. Execute the request.
10. Return the result.

## **8.1 Routing strategy**

Use deterministic routing when the request already contains sufficient information.

For example, a feature may explicitly request:

```text
Expertise: iOS
Action: create
Language: Swift
```

In this situation, running an additional analyzer may be unnecessary.

Use model-based analysis when the request is ambiguous or requires interpretation.

Avoid unnecessary model calls.

## **8.2 Execution strategy**

Start with a single specialist execution per request.

Do not implement recursive agent delegation or autonomous multi-agent collaboration unless a concrete feature requires it.

The architecture should allow future expansion without requiring a complete redesign.

## **8.3 Error handling**

Consider:

- Model unavailable.
- Unsupported device.
- Unsupported request.
- Invalid analysis result.
- Missing profile.
- Missing tool.
- Tool execution failure.
- Context limitations.
- Cancellation.
- Concurrent session requests.

Use explicit, meaningful error types.

Avoid silently returning fabricated results when execution fails.

---

# **09. Swift Concurrency**

The implementation must support Swift 6 Strict Concurrency.

Pay particular attention to:

- `Sendable` conformance.
- `sending` parameters.
- Actor isolation.
- Mutable session state.
- Tool execution.
- Shared dependencies.
- Concurrent requests.

Do not use `@unchecked Sendable` merely to silence compiler warnings.

Do not disable concurrency checking.

Use actors where shared mutable state or session isolation requires them.

Avoid unnecessary actors for immutable configurations.

When passing a `DynamicProfile` into `LanguageModelSession`, respect the ownership and isolation requirements of the actual SDK.

---

# **10. Proposed Module Organization**

Use the existing project structure as the source of truth.

The following organization is conceptual:

```text
DBCore/
└── Intelligence/
    ├── Core/
    │   └── BroIntelligenceCore.swift
    │
    ├── Orchestration/
    │   ├── BroOrchestrator.swift
    │   └── RequestAnalysis.swift
    │
    ├── Profiles/
    │   ├── AnalyzerProfile.swift
    │   ├── DeveloperProfile.swift
    │   └── DesignerProfile.swift
    │
    ├── Actions/
    │   └── ProfileActions.swift
    │
    ├── Tools/
    │   └── CoderTool.swift
    │
    └── Models/
        ├── DeveloperExpert.swift
        └── ProgrammingLanguage.swift
```

Do not move existing files solely to match this diagram.

Only propose structural changes when they improve maintainability or dependency boundaries.

---

# **11. Example Execution Scenarios**

## **Scenario A — Swift code generation**

**User request:**

Create a reusable SwiftUI button component.

Expected execution:

```text
Request
  ↓
BroIntelligenceCore
  ↓
BroOrchestrator
  ↓
Request Analysis
  ├── Expertise: iOS
  ├── Language: Swift
  ├── Action: create
  └── Capability: Code generation
  ↓
DeveloperProfile
  +
ProfileActions.create
  +
Available Tools
  ↓
Foundation Models
  ↓
Response
```

The model may generate code directly.

A tool should only be invoked when its actual capability is relevant.

## **Scenario B — Code review**

**User request:**

Review this Kotlin implementation and identify architectural problems.

Expected configuration:

```text
Profile: DeveloperProfile(Android)
Action: edit or think
Language: Kotlin
Capabilities: Code analysis, if available
```

Expected result:

- Identify relevant problems.
- Explain technical implications.
- Suggest improvements.
- Preserve intended behavior.
- Avoid unsupported assumptions.

## **Scenario C — UI design analysis**

**User request:**

Analyze this interface and suggest improvements based on Apple’s Human Interface Guidelines.

Expected configuration:

```text
Profile: DesignerProfile
Action: recognize or think
Capabilities: Image analysis, if supported
```

The system must verify that the selected model and available tools can actually process the provided input.

Do not claim image-understanding support without confirming the required APIs and capabilities.

## **Scenario D — Technical brainstorming**

**User request:**

Compare MVVM and MVI for a modular Android application.

Expected configuration:

```text
Profile: DeveloperProfile(Android)
Action: brainstorm
Language: Kotlin
Tools: None required
```

The system should avoid unnecessary tool execution.

---

# **12. Testing Strategy**

The architecture must be independently testable.

## **12.1 Profile tests**

Verify that:

- Profiles expose the intended specialization.
- Profile configuration is valid.
- Profiles do not contain orchestration logic.

## **12.2 Action tests**

Verify that:

- Actions map to the expected instructions.
- Actions remain compatible with relevant profiles.
- Domain-specific instructions are not incorrectly applied to unrelated profiles.

## **12.3 Tool tests**

Verify that:

- Tool arguments are validated.
- Tools execute their documented behavior.
- Errors are handled correctly.
- Tool invocation can be observed during testing.

## **12.4 Orchestrator tests**

Verify that:

- Requests are routed correctly.
- Unsupported capabilities are rejected.
- Profiles are resolved correctly.
- Tools are selected appropriately.
- Analyzer output is validated.
- Errors propagate correctly.

Prefer mockable abstractions for deterministic unit tests.

Do not make all unit tests depend on the availability of the on-device language model.

## **12.5 Integration tests**

Verify:

- Foundation Models availability.
- Session initialization.
- Dynamic profile configuration.
- Structured generation.
- Tool invocation.
- End-to-end request execution.

Keep model-dependent integration tests separate from deterministic unit tests.

---

# **13. Implementation Constraints**

The implementation must respect the following constraints.

### **Required**

1. Use Apple’s native Foundation Models framework.
2. Preserve the existing `DeveloperProfile` architecture.
3. Reuse `DeveloperExpert` and `ProgrammingLanguage`.
4. Evaluate and reuse `ProfileActions`.
5. Preserve separation between profiles, actions, tools, and orchestration.
6. Use Swift 6 Strict Concurrency.
7. Prefer type-safe interfaces.
8. Follow SOLID principles.
9. Avoid unnecessary dependencies.
10. Keep the architecture testable.

### **Forbidden**

Do not:

- Replace dynamic profiles with hardcoded instruction strings throughout the system.
- Create one profile for every action.
- Put orchestration logic inside tools.
- Put feature-specific business logic inside `BroIntelligenceCore`.
- Assume a tool executes merely because it is registered.
- Invent Foundation Models APIs.
- Introduce unnecessary agent frameworks.
- Implement recursive multi-agent orchestration prematurely.
- Duplicate existing enums or domain models.
- Disable concurrency safety.
- Claim generated code is validated without actually validating it.

---

# **14. Implementation Plan**

Implement incrementally.

### **Phase 1 — Architecture Review**

Inspect the existing implementation of:

- `BroIntelligenceCore`
- `DeveloperProfile`
- `ProfileActions`
- `DeveloperExpert`
- `ProgrammingLanguage`
- `CoderTool`

Identify:

- Existing responsibilities.
- Architectural inconsistencies.
- Reusable abstractions.
- Missing contracts.
- Foundation Models API compatibility.
- Swift concurrency concerns.

Do not modify code during this phase.

### **Phase 2 — Core Contracts**

Define the minimum contracts necessary for:

- Intelligence requests.
- Request analysis.
- Profile resolution.
- Tool resolution.
- Execution results.

Avoid overengineering.

### **Phase 3 — Request Analysis**

Implement the analyzer using supported Foundation Models APIs.

Prefer structured generation.

Validate analysis output against registered capabilities.

### **Phase 4 — Orchestration**

Implement `BroOrchestrator`.

Start with:

- One request.
- One selected specialist profile.
- One execution session.
- Zero or more available tools.
- One returned result.

Do not implement autonomous multi-agent collaboration.

### **Phase 5 — Intelligence Integration**

Integrate the orchestrator into `BroIntelligenceCore`.

Expose a simple API to DevBro features.

### **Phase 6 — Testing**

Implement unit and integration tests.

Verify correctness, concurrency safety, and actual tool invocation.

---

# **15. Expected Deliverables**

Before writing code, provide:

1. An assessment of the current architecture.
2. A responsibility matrix for all components.
3. A proposed dependency graph.
4. A decision on whether `ProfileActions` should remain unchanged.
5. A Foundation Models API compatibility assessment.
6. A minimal implementation plan.
7. Identified risks and trade-offs.

After the architecture is approved, implement the solution incrementally.

For each implementation step:

- Explain its responsibility.
- Identify dependencies.
- Provide production-quality Swift code.
- Respect existing conventions.
- Avoid unrelated modifications.
- Explain any necessary changes to existing components.
- Include relevant tests.

---

# **16. Final Architectural Rule**

The following responsibilities must remain independent:

**Profile = Identity & Expertise**

**Action = Intent & Behavioral Guidance**

**Tool = Executable Capability**

**Analyzer = Request Interpretation**

**Orchestrator = Routing & Coordination**

**BroIntelligenceCore = Public AI Interface**

**Foundation Models = Model Execution**

The system must be designed around composition rather than tightly coupled components.

The goal is not to create the largest possible agent architecture.

The goal is to establish a reliable foundation that allows DevBro to introduce specialized AI features without rewriting its intelligence infrastructure.

**Build the foundation first. Introduce complexity only when the product requires it.**