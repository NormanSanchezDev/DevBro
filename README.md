<p align="center">
  <img src="docs/images/banner.png" alt="DevBro: your bro for learning to code" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-27.0%2B-000000?logo=apple&logoColor=white" alt="iOS 27.0+">
  <img src="https://img.shields.io/badge/Swift%20tools-6.4-F05138?logo=swift&logoColor=white" alt="Swift tools 6.4">
  <img src="https://img.shields.io/badge/Xcode-27.2-147EFB?logo=xcode&logoColor=white" alt="Xcode 27.2">
  <img src="https://img.shields.io/badge/UI-SwiftUI%20only-0071E3" alt="SwiftUI only">
  <img src="https://img.shields.io/badge/Architecture-Clean%20%2B%20MVVM-5B00CD" alt="Clean Architecture and MVVM">
  <img src="https://img.shields.io/badge/AI-Foundation%20Models-9230E8" alt="Foundation Models">
  <img src="https://img.shields.io/badge/Backend-Supabase-3FCF8E?logo=supabase&logoColor=white" alt="Supabase">
  <img src="https://img.shields.io/badge/Tests-Swift%20Testing-FF9500" alt="Swift Testing">
</p>

## Summary & goal

DevBro is an iOS app that helps you learn to code, or level up if you already do. It starts by asking whether you know how to program, then adapts the path: a guided introduction for beginners, or a short quiz generated on device with Apple Intelligence for experienced developers.

**Goal:** be the coding "bro" that meets you where you are, with short interactive challenges, real code and on-device AI, one line at a time.

### Project status

| Area | Status |
| --- | --- |
| Splash, welcome and onboarding | Available |
| Level assessment quiz (Foundation Models) | Available |
| Email and social authentication (Supabase) | Available |
| Main screen with profile, level and sign out | Available |
| Home, Learn, Bros (AI chat) and More tabs | Planned |

## User flows

```mermaid
flowchart TD
    Splash --> Session{Active session?}
    Session -- Yes --> Main[Main screen]
    Session -- No --> Welcome
    Welcome -- I already have an account --> SignIn[Sign in]
    Welcome -- Get started --> Experience{Do you know how to code?}
    Experience -- Starting from scratch --> How[How DevBro works]
    Experience -- I know how to code --> Tutorial[Quiz tutorial]
    Tutorial --> Quiz[On-device AI quiz]
    Quiz --> Seniority[Level assigned]
    Seniority --> How
    How --> Ready[Almost ready]
    Ready --> SignUp[Create account]
    SignUp --> Confirm[Email confirmation or OAuth]
    SignIn --> Main
    Confirm --> Main
```

- **Onboarding is resumable.** Progress is saved locally, so reopening the app returns you to the step where you left off.
- **Authentication** supports email and password, plus Google, LinkedIn and Apple when enabled by configuration.
- **Deep links** complete email confirmation and OAuth callbacks.

## Architecture

MVVM in the presentation layer and Clean Architecture across local Swift packages. Dependencies point towards the domain, which depends on nothing.

```mermaid
flowchart LR
    App[DevBro app<br/>composition root] --> Presentation[DBPresentation]
    App --> Data[DBData]
    App --> Domain[DBDomain]
    App --> Core[DBCore]
    Presentation --> Design[DBDesignSystem]
    Presentation --> Domain
    Data --> Domain
    Data --> Core
    Data --> Supabase[(Supabase)]
```

Every feature follows the same path:

```text
View → ViewModel → UseCase → Repository (protocol) → RepositoryImpl → DataSource
```

| Module | Responsibility |
| --- | --- |
| `DevBro` | `@main`, configuration and dependency assembly |
| `DBPresentation` | Views, view models, screen models, navigation and localized copy (English and Spanish) |
| `DBDomain` | Entities, errors, repository contracts and use cases |
| `DBData` | Repository implementations, data sources and mapping |
| `DBDesignSystem` | Reusable components, design tokens and theme |
| `DBCore` | BroIntelligence, built on Apple Foundation Models |
| `DBShared` | Reserved for framework-free utilities used by two or more modules |

The detailed technical documentation (in Spanish) starts at the [technical index](Documentation/DevBro/02%20-%20Technical/00%20-%20%C3%8Dndice%20t%C3%A9cnico.md).

## Design patterns

| Pattern | Where it is used |
| --- | --- |
| **MVVM** | `@MainActor @Observable` view models own the state of each screen |
| **Clean Architecture** | Layer boundaries enforced by separate Swift packages |
| **Repository** | Protocols in `DBDomain`, implementations in `DBData` |
| **Use Case** | One type per business action, such as `SignUpUseCase` |
| **Dependency Injection** | Initializer injection from the composition root, without singletons |
| **Router** | `AppRouter` and `AppRoute` drive all navigation |
| **Model-driven components** | Design system views are configured through `init(model:)` |
| **Design tokens** | `DBSpacing`, `DBSize`, `DBRadius` and `DBShadow` replace layout literals |
| **Specialist profiles** | `BroIntelligenceCore` routes requests to focused AI specialists |
| **Test doubles** | Protocol-based fakes make each layer testable in isolation |

## Screenshots

| Welcome | Experience | Quiz tutorial |
| :---: | :---: | :---: |
| <img src="docs/images/screenshots/welcome.png" alt="Welcome screen" width="250"> | <img src="docs/images/screenshots/experience.png" alt="Programming experience screen" width="250"> | <img src="docs/images/screenshots/quiz-tutorial.png" alt="Quiz tutorial screen" width="250"> |
| **How it works** | **Almost ready** | **Create account** |
| <img src="docs/images/screenshots/how-it-works.png" alt="How it works screen" width="250"> | <img src="docs/images/screenshots/ready.png" alt="Almost ready screen" width="250"> | <img src="docs/images/screenshots/sign-up.png" alt="Create account screen" width="250"> |

## Getting started

### Requirements

- Xcode 27.2 and an iOS 27 simulator or device
- A Supabase project
- A device that supports Apple Intelligence to generate the quiz

### Configuration

1. Clone the repository and enable the Git hooks:

   ```sh
   git clone https://github.com/NormanSanchezDev/DevBro.git
   cd DevBro
   brew install gitleaks
   git config core.hooksPath .githooks
   ```

2. Create `DevBro/DevBro.local.xcconfig`. Git ignores this file.

   ```text
   DEVBRO_SUPABASE_URL = https:/$()/your-project.supabase.co
   DEVBRO_SUPABASE_PUBLISHABLE_KEY = your-publishable-key
   DEVBRO_AUTH_PROVIDERS = google,linkedin,apple
   ```

   Use the publishable key only. Never put a secret or service role key in the app.

3. In Supabase, allow these redirect URLs:

   ```text
   dev.normansanchez.devbro://auth/confirm
   dev.normansanchez.devbro://auth/oauth
   ```

4. Open `DevBro.xcworkspace` and run the `DevBro` scheme.

### Tests

Each package is tested from its own folder:

```sh
cd DBDomain
xcodebuild test -scheme DBDomain -destination 'platform=iOS Simulator,name=iPhone Air'
```

## Secret safety

Local configuration, signing material and `.env` files are ignored by Git. The pre-commit hook in `.githooks` blocks those files and scans staged changes with [gitleaks](https://github.com/gitleaks/gitleaks).

---

<p align="center">
  <strong>Created by Norman Sanchez</strong><br>
  Mobile Architect<br>
  <a href="https://normansanchez.dev">normansanchez.dev</a>
</p>
