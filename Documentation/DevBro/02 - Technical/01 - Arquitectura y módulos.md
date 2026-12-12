# Arquitectura y módulos

## Grafo de dependencias

```mermaid
graph TD
    App[DevBro app] --> Presentation[DBPresentation]
    App --> Data[DBData]
    App --> Domain[DBDomain]
    App --> Core[DBCore]
    Presentation --> DesignSystem[DBDesignSystem]
    Presentation --> Domain
    Data --> Domain
    Data --> Core
    Data --> Supabase
    DesignSystem --> Lottie
```

`DBDomain` no depende de nada. `DBShared` hoy no tiene dependientes.

## Responsabilidad de cada módulo

| Módulo | Contiene | No puede contener |
| --- | --- | --- |
| `DevBro` (app) | `@main`, configuración y ensamblado de dependencias | Pantallas o reglas de negocio |
| `DBPresentation` | Vistas, ViewModels, modelos de pantalla, navegación y textos de la app | Supabase, persistencia o `DBData` |
| `DBDomain` | Entidades, errores, contratos de repositorio y casos de uso | SwiftUI, textos de UI o SDK externos |
| `DBData` | Implementaciones de repositorio, fuentes de datos y mapeo | Vistas o navegación |
| `DBDesignSystem` | Componentes, tokens, tema y recursos propios | Tipos de dominio o errores de la app |
| `DBCore` | BroIntelligence: perfiles, orquestación y sesiones de Foundation Models | UI o dominio de la app |
| `DBShared` | Utilidades sin frameworks que usen dos o más módulos | Entidades, texto o UI |

Antes de poner algo en `DBShared`, pregunta a qué capa pertenece. Si es una regla o un dato del negocio, va en `DBDomain`. Si es algo que se ve, va en `DBPresentation` o `DBDesignSystem`.

## Flujo de una operación

```text
View → ViewModel → UseCase → Repository (protocolo) → RepositoryImpl → DataSource → Supabase / archivo / DBCore
```

- El protocolo del repositorio vive en `DBDomain` y su implementación en `DBData`. Así `DBData` depende del dominio y no al revés.
- El repositorio traduce los tipos y errores externos a tipos de dominio. Ejemplo: `AuthenticationRepositoryImpl.map` convierte `AuthError` de Supabase en `AuthenticationError`.
- El ViewModel traduce los errores de dominio a `FlowMessage`, que es un tipo de presentación.

## Flujo de arranque

`DevBroApp.assemble` construye el grafo, `RootView` crea el `NavigationStack` y `AppSessionViewModel` restaura sesión y progreso para decidir la primera pantalla.

Siguiente: [[02 - Carpetas y nombres]]
