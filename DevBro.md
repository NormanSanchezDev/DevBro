# **Architecture & Dependency Injection**

## **Summary**

DevBro is a modular iOS application built with SwiftUI, MVVM, Clean Architecture, and Swift Package Manager.

The application currently consists of six architectural modules:

- `DevBro` — Main iOS application.
- `DBPresentation` — Presentation layer.
- `DBDesignSystem` — Shared UI components and design tokens.
- `DBDomain` — Business entities, repository contracts, and UseCases.
- `DBData` — Repository implementations, DataSources, persistence, and external integrations.
- `DBCore` — Shared infrastructure and core capabilities, including BroIntelligence.

**Important:** `DBData` and `DBDomain` may currently contain little or no implementation. This is expected because their architecture has not yet been established.

Their current state must not be interpreted as permission to introduce a different architecture, merge modules, or move business logic into the presentation layer.

The objective is to establish the architecture required to support authentication, onboarding, dependency injection, and future application features while preserving existing implementations.

---

## **Requirements**

### **General Architecture**

DevBro must follow:

- Clean Architecture.
- MVVM.
- Repository Pattern.
- DataSource Pattern.
- Dependency Injection through constructor injection.
- Protocol-oriented programming.
- Swift Concurrency.
- Swift Package Manager modularization.

The architecture must preserve separation of concerns and dependency direction.

### **Module Responsibilities**

|**Module**|**Responsibility**|
|---|---|
|DevBro App|Composition Root, application initialization, configuration, dependency assembly|
|DBPresentation|Views, ViewModels, AppRouter, AppRoute, AppDependencies, presentation state|
|DBDesignSystem|Reusable UI components, themes, tokens, visual models|
|DBDomain|Domain entities, repository protocols, UseCases, business errors|
|DBData|Repository implementations, DataSources, DTOs, mappers, Supabase integration|
|DBCore|Shared core capabilities, including the existing BroIntelligence implementation|

### **Dependency Rules**

The intended dependency graph is:

```mermaid
flowchart TD
    APP[DevBro App]

    P[DBPresentation]
    DS[DBDesignSystem]
    D[DBDomain]
    DATA[DBData]
    CORE[DBCore]

    APP --> P
    APP --> DATA
    APP --> D
    APP --> CORE

    P --> DS
    P --> D

    DATA --> D
    DATA --> CORE
```

Arrows represent compile-time dependencies.

The following rules are mandatory:

- `DBDomain` must not depend on `DBData`.
- `DBDomain` must not depend on `DBPresentation`.
- `DBDomain` must not depend on Supabase.
- `DBData` must not depend on `DBPresentation`.
- `DBDesignSystem` must not contain business logic.
- `DBPresentation` must not import Supabase.
- `DBPresentation` must not instantiate concrete repositories or DataSources.
- `DBCore` must not depend on `DBPresentation`.
- The application target is responsible for assembling concrete dependencies.

The graph is the intended architecture. Inspect the existing package manifests before introducing or changing dependencies.

Do not create circular dependencies.

---

## **Dependency Injection**

### **Existing Implementation**

The project already defines `AppDependencies` inside `DBPresentation`.

Current implementation:

```swift
import SwiftUI

@MainActor
public struct AppDependencies {

    public let splashIcon: Image
    public let splashDuration: Duration

    public init(
        splashIcon: Image,
        splashDuration: Duration = .seconds(2)
    ) {
        self.splashIcon = splashIcon
        self.splashDuration = splashDuration
    }
}
```

This implementation must be preserved and extended.

`AppDependencies` is the dependency container exposed to the presentation layer.

It must receive dependencies through its initializer rather than constructing infrastructure services internally.

### **Composition Root**

The main `DevBro` application target must act as the Composition Root.

It is responsible for:

1. Loading application configuration.
2. Initializing the Supabase client.
3. Creating concrete DataSources.
4. Creating repository implementations.
5. Injecting repositories into UseCases.
6. Constructing `AppDependencies`.
7. Providing `AppDependencies` to `RootView`.

Expected dependency assembly:

```text
DevBro App
    │
    ├── Application Configuration
    │
    ├── SupabaseClient
    │
    ├── SupabaseAuthenticationDataSource
    │
    ├── AuthenticationRepositoryImpl
    │
    ├── Authentication UseCases
    │
    ├── Onboarding UseCases
    │
    └── AppDependencies
            │
            └── RootView
                    │
                    ├── AppRouter
                    │
                    ├── AppSessionViewModel
                    │
                    ├── WelcomeViewModel
                    │
                    ├── ProgrammingExperienceViewModel
                    │
                    ├── SignInViewModel
                    │
                    └── SignUpViewModel
```

The Composition Root must be the only place responsible for assembling the complete dependency graph.

Infrastructure dependencies must not be instantiated inside SwiftUI Views.

### **AppDependencies Extension**

Extend the existing `AppDependencies` to include the dependencies required by presentation features.

Suggested structure:

```swift
import SwiftUI
import DBDomain

@MainActor
public struct AppDependencies {

    // MARK: - Splash

    public let splashIcon: Image
    public let splashDuration: Duration

    // MARK: - Authentication

    public let signInWithEmail: SignInWithEmailUseCase
    public let signInWithProvider: SignInWithProviderUseCase
    public let signUp: SignUpUseCase
    public let signOut: SignOutUseCase
    public let getCurrentSession: GetCurrentSessionUseCase
    public let observeAuthState: ObserveAuthStateUseCase

    // MARK: - Onboarding

    public let getOnboardingProgress: GetOnboardingProgressUseCase
    public let saveOnboardingProgress: SaveOnboardingProgressUseCase
    public let completeOnboarding: CompleteOnboardingUseCase

    // MARK: - Initialization

    public init(
        splashIcon: Image,
        splashDuration: Duration = .seconds(2),
        signInWithEmail: SignInWithEmailUseCase,
        signInWithProvider: SignInWithProviderUseCase,
        signUp: SignUpUseCase,
        signOut: SignOutUseCase,
        getCurrentSession: GetCurrentSessionUseCase,
        observeAuthState: ObserveAuthStateUseCase,
        getOnboardingProgress: GetOnboardingProgressUseCase,
        saveOnboardingProgress: SaveOnboardingProgressUseCase,
        completeOnboarding: CompleteOnboardingUseCase
    ) {
        self.splashIcon = splashIcon
        self.splashDuration = splashDuration

        self.signInWithEmail = signInWithEmail
        self.signInWithProvider = signInWithProvider
        self.signUp = signUp
        self.signOut = signOut
        self.getCurrentSession = getCurrentSession
        self.observeAuthState = observeAuthState

        self.getOnboardingProgress = getOnboardingProgress
        self.saveOnboardingProgress = saveOnboardingProgress
        self.completeOnboarding = completeOnboarding
    }
}
```

**Implementation note:**

This is a proposed target structure, not an existing implementation.

The referenced UseCases must be defined in `DBDomain` before this code can compile.

Codex must inspect the repository and adapt the implementation to existing naming conventions and APIs.

Do not introduce placeholder UseCases merely to satisfy compilation.

As the number of features grows, feature-specific dependency containers may be introduced to avoid an excessively large initializer.

---

## **DBDomain**

`DBDomain` represents the application’s business layer.

It must contain:

- Domain entities.
- Repository contracts.
- UseCases.
- Business rules.
- Domain errors.

Suggested organization:

```text
DBDomain/
└── Sources/
    └── DBDomain/
        ├── Authentication/
        │   ├── Entities/
        │   ├── Models/
        │   ├── Repositories/
        │   │   └── AuthenticationRepository.swift
        │   ├── UseCases/
        │   │   ├── SignInWithEmailUseCase.swift
        │   │   ├── SignInWithProviderUseCase.swift
        │   │   ├── SignUpUseCase.swift
        │   │   ├── SignOutUseCase.swift
        │   │   ├── GetCurrentSessionUseCase.swift
        │   │   └── ObserveAuthStateUseCase.swift
        │   └── Errors/
        │
        └── Onboarding/
            ├── Entities/
            ├── Repositories/
            │   └── OnboardingRepository.swift
            └── UseCases/
                ├── GetOnboardingProgressUseCase.swift
                ├── SaveOnboardingProgressUseCase.swift
                └── CompleteOnboardingUseCase.swift
```

### **Repository Contracts**

Repositories must be defined as protocols in `DBDomain`.

Example:

```swift
public protocol AuthenticationRepository: Sendable {

    func signIn(
        email: String,
        password: String
    ) async throws -> AuthSession

    func signUp(
        email: String,
        password: String
    ) async throws -> SignUpResult

    func signOut() async throws

    func getCurrentSession() async throws -> AuthSession?
}
```

The types `AuthSession` and `SignUpResult` are domain models that must be defined as part of the implementation.

The complete authentication contract must also support external providers and authentication-state observation.

OAuth initiation and session completion must be modeled separately when required by the provider’s authentication flow.

### **UseCases**

Each UseCase must:

- Represent a meaningful business operation.
- Depend on repository protocols.
- Receive dependencies through its initializer.
- Avoid direct references to Supabase.
- Avoid SwiftUI dependencies.
- Be independently testable.

Example:

```swift
public struct SignInWithEmailUseCase: Sendable {

    private let repository: any AuthenticationRepository

    public init(
        repository: any AuthenticationRepository
    ) {
        self.repository = repository
    }

    public func execute(
        email: String,
        password: String
    ) async throws -> AuthSession {
        try await repository.signIn(
            email: email,
            password: password
        )
    }
}
```

UseCases must not instantiate concrete repositories.

---

## **DBData**

`DBData` implements the contracts defined in `DBDomain`.

It is responsible for:

- Supabase integration.
- Repository implementations.
- Remote DataSources.
- Local DataSources.
- DTOs.
- Data mapping.
- Infrastructure error mapping.
- Persistence.

Suggested organization:

```text
DBData/
└── Sources/
    └── DBData/
        ├── Authentication/
        │   ├── Repositories/
        │   │   └── AuthenticationRepositoryImpl.swift
        │   ├── DataSources/
        │   │   ├── AuthenticationRemoteDataSource.swift
        │   │   └── SupabaseAuthenticationDataSource.swift
        │   ├── DTOs/
        │   ├── Mappers/
        │   └── Errors/
        │
        ├── Onboarding/
        │   ├── Repositories/
        │   │   └── OnboardingRepositoryImpl.swift
        │   └── DataSources/
        │       └── OnboardingLocalDataSource.swift
        │
        └── Providers/
            └── Supabase/
                ├── SupabaseConfiguration.swift
                └── SupabaseClientProvider.swift
```

### **Repository Implementations**

Repository implementations must:

- Conform to protocols defined in `DBDomain`.
- Receive DataSources through constructor injection.
- Coordinate the required data operations.
- Convert infrastructure models into domain entities.
- Translate infrastructure errors into domain errors.

### **DataSources**

DataSources must:

- Encapsulate access to specific data providers.
- Avoid business rules.
- Avoid presentation dependencies.
- Return infrastructure models.
- Support testing through protocols or equivalent abstractions.

### **Supabase Authentication**

Supabase is the initial authentication provider.

The implementation must support:

- Email and password.
- Google OAuth.
- LinkedIn OAuth/OIDC.
- Sign in with Apple, when configured.
- Session restoration.
- Sign out.
- Authentication state changes.
- Email confirmation.
- Deep Link callbacks.

Provider availability and exact SDK APIs must be verified against the installed Supabase SDK and project configuration.

Do not assume that all OAuth providers return a session synchronously.

Do not expose Supabase-specific types through `DBDomain`.

---

## **DBPresentation**

`DBPresentation` owns:

- SwiftUI Views.
- ViewModels.
- AppRouter.
- AppRoute.
- AppDependencies.
- Presentation state.
- Navigation coordination.

### **Existing RootView**

The current implementation already uses:

```swift
@State private var router = AppRouter()
@State private var isShowingSplash = true

let dependencies: AppDependencies
```

And:

```swift
NavigationStack(path: $router.path) {
    handleNavigation(for: router.root)
        .navigationDestination(for: AppRoute.self) { route in
            handleNavigation(for: route)
        }
}
```

This implementation must be preserved as the navigation foundation.

### **ViewModel Dependency Injection**

ViewModels must receive their required UseCases through their initializers.

Example:

```swift
@MainActor
@Observable
public final class SignInViewModel {

    private let signInWithEmail: SignInWithEmailUseCase
    private let router: AppRouter

    public init(
        signInWithEmail: SignInWithEmailUseCase,
        router: AppRouter
    ) {
        self.signInWithEmail = signInWithEmail
        self.router = router
    }
}
```

The ViewModel must not instantiate its own UseCases, repositories, or Supabase client.

### **RootView Integration**

`RootView` must use `AppDependencies` to construct ViewModels.

Example:

```swift
case .signIn:
    SignInView(
        viewModel: .init(
            signInWithEmail: dependencies.signInWithEmail,
            router: router
        )
    )
```

This example assumes `.signIn` has been added to `AppRoute`.

Existing navigation cases must remain functional.

### **AppRouter**

The existing `AppRouter` must remain the primary navigation mechanism.

Its current responsibilities include:

- Root route management.
- Navigation path management.
- Push navigation.
- Pop navigation.
- Resetting the navigation stack.
- Replacing the root route.

Authentication and onboarding navigation must integrate with this router.

Do not create a second navigation coordinator.

### **Authentication State**

Introduce an application-level session coordinator or ViewModel responsible for observing authentication state.

It should consume:

- `GetCurrentSessionUseCase`.
- `ObserveAuthStateUseCase`.
- Onboarding progress UseCases.

It must determine whether the application should present:

- Onboarding.
- Sign in.
- Main application.

`RootView` must not directly communicate with Supabase.

### **Splash Behavior**

The existing Splash overlay must be preserved.

`SplashView` must remain presentation-only.

Authentication initialization may occur while Splash is visible, but Splash must not own that process.

The existing `isIntroFinished` environment value must continue to control entrance animations.

The initial destination must not expose protected content before authentication state has been resolved.

If authentication initialization takes longer than the Splash duration, the application must maintain an appropriate loading state until the destination is known.

---

## **DBCore**

`DBCore` contains shared core capabilities.

The project already includes BroIntelligence-related functionality.

Before modifying this module:

1. Inspect its existing public APIs.
2. Identify its current responsibilities.
3. Determine whether authentication requires any existing shared capability.
4. Avoid moving authentication business logic into DBCore.
5. Avoid duplicating existing infrastructure.

Authentication repositories belong in `DBDomain` and `DBData`, not in `DBCore`.

Do not turn `DBCore` into a global service container.

---

## **DBDesignSystem**

`DBDesignSystem` must remain independent of application business logic.

It owns:

- UI components.
- Design tokens.
- Themes.
- Typography.
- Colors.
- Reusable visual models.
- Component-level animations.

It must not:

- Import Supabase.
- Import DBData.
- Execute UseCases.
- Access authentication repositories.
- Manage application navigation.
- Determine authentication state.

Presentation ViewModels must transform domain information into the models required by Design System components.

---

## **Technical Overview**

### **Dependency Resolution**

The expected runtime flow is:

```mermaid
sequenceDiagram
    participant App as DevBro App
    participant DI as Composition Root
    participant Data as DBData
    participant Domain as DBDomain
    participant Root as RootView
    participant VM as SignInViewModel

    App->>DI: Initialize application
    DI->>Data: Create Supabase client
    DI->>Data: Create authentication DataSource
    DI->>Data: Create repository implementation
    DI->>Domain: Create UseCases with repository
    DI->>Root: Inject AppDependencies

    Root->>VM: Create ViewModel with UseCases
    VM->>Domain: Execute SignInWithEmailUseCase
    Domain->>Data: AuthenticationRepository.signIn()
    Data->>Data: SupabaseAuthenticationDataSource
    Data-->>Domain: AuthSession
    Domain-->>VM: Authentication result
    VM-->>Root: Authentication state updated
```

The diagram represents the logical flow. Domain contracts are implemented by DBData at runtime; DBDomain does not import DBData.

### **Dependency Lifetime**

- The Supabase client should be created once per application dependency graph.
- Repository implementations should be reused when they represent shared services.
- UseCases should receive their repositories through constructor injection.
- ViewModels should have lifetimes appropriate to their screens.
- The application session observer should have an application-level lifetime.
- Navigation state must not be recreated during ordinary SwiftUI body updates.

### **Concurrency**

- UI state mutations must occur on the MainActor.
- Repository and DataSource operations should use async/await.
- Shared mutable state must be concurrency-safe.
- Avoid unnecessary `@unchecked Sendable`.
- Use AsyncSequence or another appropriate mechanism for authentication-state observation.
- Ensure observation tasks are cancelled when their owning lifecycle ends.

### **Testing**

The architecture must support:

**DBDomain**

- UseCase unit tests.
- Mock repository implementations.
- Business-rule validation.

**DBData**

- Repository tests with fake DataSources.
- DTO mapping tests.
- Infrastructure error mapping tests.
- Authentication-state mapping tests.

**DBPresentation**

- ViewModel tests using fake UseCases or repository-backed test dependencies.
- Navigation-state tests.
- Authentication-state transition tests.
- Onboarding flow tests.

Tests must not require real Supabase credentials for ordinary unit testing.

---

## **Happy Paths**

### **Application Initialization**

**Given** the DevBro application starts.

**When** the Composition Root initializes the application.

**Then**:

1. Application configuration is loaded.
2. Supabase is initialized.
3. Authentication DataSources are created.
4. Repository implementations are created.
5. UseCases are constructed.
6. `AppDependencies` is initialized.
7. `RootView` receives its dependencies.
8. Authentication state is resolved.
9. The appropriate initial route is presented.

### **Email Authentication**

**Given** a user enters valid credentials.

**When** `SignInViewModel` executes `SignInWithEmailUseCase`.

**Then**:

1. The UseCase invokes `AuthenticationRepository`.
2. The repository implementation invokes its DataSource.
3. The DataSource authenticates using Supabase.
4. The result is mapped into domain entities.
5. The ViewModel receives the authentication result.
6. The application session state is updated.
7. The navigation system presents the authenticated flow.

### **OAuth Authentication**

**Given** a user selects Google, LinkedIn, or Apple.

**When** authentication begins.

**Then**:

1. The ViewModel executes the corresponding authentication UseCase.
2. The repository initiates the provider-specific flow.
3. Supabase coordinates authentication.
4. The application processes the authentication callback when required.
5. The session is validated.
6. The authentication observer publishes the updated state.
7. The application transitions to the appropriate authenticated route.

---

## **Unhappy Paths**

### **Dependency Initialization Failure**

**Given** a required infrastructure dependency cannot be initialized.

**When** the Composition Root starts.

**Then**:

- The application must not silently substitute an invalid dependency.
- The failure must be handled explicitly.
- Sensitive configuration values must not be logged.
- The application must not present authenticated content without a valid session.

### **Authentication Failure**

**Given** Supabase returns an authentication error.

**When** the DataSource receives the error.

**Then**:

- The repository maps the error to a domain-level error.
- The UseCase propagates the result.
- The ViewModel updates its presentation state.
- The UI displays an appropriate message.
- Infrastructure error details must not leak into the UI.

### **OAuth Callback Failure**

**Given** an OAuth authentication flow was initiated.

**When** the callback is invalid, cancelled, or cannot establish a session.

**Then**:

- The application must not assume authentication succeeded.
- The user must remain in an unauthenticated state.
- The failure must be handled without corrupting navigation.
- The user must be able to retry authentication.

### **Session Restoration Failure**

**Given** the application attempts to restore a previous session.

**When** the session is invalid or expired.

**Then**:

- The application must resolve the user as unauthenticated when appropriate.
- The onboarding completion state must remain independent.
- The application must present the correct sign-in flow.
- Protected content must remain inaccessible.

---

## **Implementation Instructions for Codex**

Before writing code, inspect:

1. All six existing modules and their `Package.swift` files.
2. The current `AppDependencies` implementation.
3. The current `RootView`.
4. The current `AppRouter` and `AppRoute`.
5. The existing ViewModels and their initialization patterns.
6. The current `DBCore` implementation.
7. Any existing Supabase configuration or integration.
8. Existing dependency injection conventions.
9. The current project documentation.

### **Implementation Order**

Follow this order:

1. Inspect and document the existing dependency graph.
2. Identify reusable implementations.
3. Establish domain entities and repository contracts.
4. Implement authentication UseCases.
5. Implement DBData DataSources and repositories.
6. Integrate Supabase authentication.
7. Create the application Composition Root.
8. Extend `AppDependencies`.
9. Inject UseCases into ViewModels.
10. Integrate authentication state with `RootView`.
11. Update `AppRoute` only where required.
12. Add tests for the implemented behavior.
13. Verify compilation and module boundaries.

### **Restrictions**

**DO NOT:**

- Replace the existing architecture.
- Delete or rewrite working components unnecessarily.
- Move Supabase into DBPresentation.
- Import DBData from DBDomain.
- Instantiate repositories inside ViewModels.
- Instantiate Supabase clients inside Views.
- Introduce a global Service Locator.
- Add a dependency injection framework without justification.
- Duplicate AppRouter.
- Create a second authentication-state management system.
- Move business logic into DBDesignSystem.
- Create empty placeholder implementations and report them as completed.
- Assume APIs or modules exist without inspecting the repository.

**DO:**

- Preserve existing code wherever possible.
- Extend the current `AppDependencies`.
- Use constructor injection.
- Keep module boundaries explicit.
- Prefer protocol abstractions for external dependencies.
- Reuse existing services and components.
- Maintain compatibility with the project’s Swift configuration.
- Validate the dependency graph before implementing.
- Ensure new code compiles.
- Document unresolved decisions rather than inventing behavior.

### **Expected Result**

The final implementation should provide:

- A clear modular dependency graph.
- Domain-level authentication contracts.
- Authentication UseCases.
- Supabase-backed repository implementations.
- Remote authentication DataSources.
- A centralized Composition Root.
- An extended `AppDependencies`.
- ViewModels receiving dependencies through their initializers.
- Authentication-state integration with the existing `RootView`.
- Support for email/password and configured OAuth providers.
- Testable business and data layers.

**The objective is not to introduce a new architecture. The objective is to complete the existing DevBro architecture while respecting its current modular structure and dependency injection mechanisms.**