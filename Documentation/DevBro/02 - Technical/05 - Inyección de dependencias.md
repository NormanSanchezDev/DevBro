# Inyección de dependencias

Inyección por inicializador, sin librerías y sin singletons. El único punto que conoce las implementaciones concretas es la app.

## Cadena

```text
DevBroApp.assemble
  cliente y fuentes de datos
    → RepositoryImpl
      → UseCase
        → AuthenticationUseCases / OnboardingUseCases / AssessmentUseCases
          → AppDependencies
            → RootView
              → ViewModel de cada pantalla
```

## Composition root

```swift
let progress = OnboardingRepositoryImpl(source: OnboardingFileDataSource(file: progressFile))

AppDependencies(
    ...
    onboarding: .init(load: .init(repository: progress), save: .init(repository: progress),
                      complete: .init(repository: progress)),
    assessment: .init(bank: BankQuestionRepository(), local: assessments,
                      remote: remoteAssessments, insight: insight),
    ...
)
```

## Dentro de Presentation

`RootView.handleNavigation(for:)` crea cada ViewModel y le pasa solo lo que usa:

```swift
case .quiz:
    QuizView(viewModel: .init(session: session, useCases: dependencies.assessment))
```

`AppSessionViewModel` es el estado compartido del flujo (sesión, progreso y router). Las pantallas lo reciben por inicializador, no por `@Environment`.

`@Environment` se reserva para valores ambientales de la UI: tema (`dbTheme`), locale, Reduce Motion y `isIntroFinished`.

## Reglas

- Un ViewModel depende de casos de uso, no de repositorios ni de `DBData`.
- Un caso de uso depende de un protocolo `any <Área>Repository`.
- Un repositorio depende de un protocolo de fuente de datos cuando el origen se puede sustituir.
- Si una dependencia nueva no cabe en un contenedor existente de `DI/Models`, crea otro `<Área>UseCases`.

## Añadir una dependencia

1. Protocolo en `DBDomain`.
2. Caso de uso en `DBDomain`.
3. Implementación en `DBData`.
4. Propiedad en el contenedor de `DI/Models`.
5. Construcción en `DevBroApp.assemble`.
6. Doble de prueba en los tests.

## Pruebas

`AppSessionTests.swift` define `sessionFixture`, que monta el grafo completo con `TestAuth`, `TestProgress`, `TestBank`, `TestAssessments`, `TestRemote` y `TestInsight`. Los dobles cumplen los protocolos de dominio, así que no hace falta red ni disco.
