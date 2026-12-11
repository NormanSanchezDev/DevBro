# ``DBCore``

Generate text for software engineering and interface design tasks using Apple's on-device language model.

## Overview

Use ``BroIntelligenceCore`` with a free-form prompt or create an ``IntelligenceRequest`` with an explicit route. The route specifies a specialist, an action and any requirements the calling feature already knows. The core reports request and availability failures as ``IntelligenceError`` values and can also surface errors from Foundation Models or cancellation.

## Topics

### Generating text

- <doc:ChoosingAnIntelligenceRoute>
- ``BroIntelligenceCore``
- ``IntelligenceRequest``
- ``IntelligenceRequest/Route``

### Describing the task

- ``IntelligenceSpecialist``
- ``ProfileActions``
- ``ProgrammingLanguage``
- ``IntelligenceCapability``

### Handling request failures

- ``IntelligenceError``
