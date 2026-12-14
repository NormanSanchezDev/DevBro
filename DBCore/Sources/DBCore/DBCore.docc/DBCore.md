# ``DBCore``

Generate developer education and interface design answers with Apple's on-device
language model.

## Overview

``BroIntelligenceCore`` is the entry point. Give it a prompt and it infers the
specialist and the action, or give it an ``IntelligenceRequest`` with a route when the
feature already knows them.

```swift
let intelligence = BroIntelligenceCore()

do {
    let answer = try await intelligence.generate("Explain actors with a short Swift example.")
    print(answer)
} catch let error as IntelligenceError {
    print(error.localizedDescription)
}
```

The model must be available on the device. ``IntelligenceError`` describes why a
request can't run.

## Topics

### Generating answers

- ``BroIntelligenceCore``
- ``IntelligenceRequest``
- ``IntelligenceError``

### Teaching a lesson

- ``LessonBrief``
- ``TeacherLesson``
- ``TeacherSceneElement``
- ``TeacherSymbol``

### Keeping a conversation

- ``ConversationContext``
- ``MemoryExtraction``
- ``TextEmbedder``

### Routing a request

- ``IntelligenceSpecialist``
- ``DeveloperExpert``
- ``DeveloperProfile``
- ``ProfileActions``
- ``ProgrammingLanguage``
- ``IntelligenceCapability``

### Types not yet connected to the routing catalog

- ``CoderTool``
- ``DesignTool``
- ``DesignStyle``
- ``ModelProcessingMode``
