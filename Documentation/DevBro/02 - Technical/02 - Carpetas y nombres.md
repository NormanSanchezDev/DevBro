# Carpetas y nombres

## Repositorio

```text
DevBro.xcworkspace
DevBro/                 app, pruebas de app y de UI
DBPresentation/
DBDomain/
DBData/
DBDesignSystem/
DBCore/
DBShared/
Documentation/DevBro/   este vault
.agents/                guías para agentes
```

Los módulos usan el prefijo `DB`.

## DBPresentation

```text
Sources/DBPresentation/
├── DI/                     AppDependencies y DI/Models/<Área>UseCases
├── Extension/              <Tipo>+<Tema>.swift
├── Features/<Feature>/
│   ├── Model/              <Feature>UI y tipos propios de la feature
│   ├── Component/          vistas compartidas solo dentro de la feature
│   ├── <Pantalla>/         una carpeta por pantalla cuando hay varias
│   ├── <Feature>View.swift
│   └── <Feature>ViewModel.swift
├── General/                pantallas ajenas a un flujo
├── Navigation/             AppRoute y AppRouter
├── Resources/              Localizable.xcstrings y Media.xcassets
└── Root/                   RootView, AppSessionViewModel y FlowMessage
```

Features actuales: `Authentication`, `Main`, `Onboarding`, `ProgrammingExperience`, `Splash` y `Welcome`.

## DBDomain

```text
Sources/DBDomain/<Área>/
├── Entities/
├── Errors/
├── Models/          datos de entrada y salida de los casos de uso
├── Repositories/    protocolos
└── UseCases/
```

## DBData

```text
Sources/DBData/
├── Configuration/
├── DataSource/          implementaciones
│   └── Protocol/        contratos de las fuentes
├── Providers/           creación de clientes externos
└── Repositories/        implementaciones de los contratos de dominio
```

## DBDesignSystem

```text
Sources/DBDesignSystem/
├── Foundations/                     tokens y tema
├── Components/<Nombre>/             piezas atómicas
├── ComplexComponents/<Nombre>/      composiciones
│   ├── DB<Nombre>.swift
│   └── Model/DB<Nombre>Model.swift
└── Resources/
```

## Nombres

| Elemento | Patrón | Ejemplo |
| --- | --- | --- |
| Vista de pantalla | `<Feature>View` | `WelcomeView` |
| ViewModel | `<Feature>ViewModel` | `WelcomeViewModel` |
| Modelo de pantalla | `<Feature>UI` | `WelcomeUI` |
| Componente | `DB<Nombre>` | `DBText` |
| Modelo de componente | `DB<Nombre>Model` | `DBTextModel` |
| Variante de componente | `DB<Nombre>Type` o `Variant` | `DBButtonType` |
| Caso de uso | `<Verbo><Objeto>UseCase` | `SignOutUseCase` |
| Contrato de repositorio | `<Área>Repository` | `OnboardingRepository` |
| Implementación | `<Área>RepositoryImpl` | `OnboardingRepositoryImpl` |
| Fuente de datos | `<Origen><Área>DataSource` | `SupabaseAuthenticationDataSource` |
| Extensión | `<Tipo>+<Tema>.swift` | `Onboarding+Extensions.swift` |

Un tipo principal por archivo, con el mismo nombre que el archivo. Evita que una vista y un tipo de dominio se llamen igual: el tipo local tapa al importado y rompe la compilación. Por eso el enum del onboarding se llama `OnboardingPageKind` y la vista `OnboardingPage`.
