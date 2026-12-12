# Concurrencia y pruebas

## Configuración actual

| Target | Modo | Aislamiento por defecto |
| --- | --- | --- |
| App `DevBro` | Swift 5 con `ApproachableConcurrency` | `MainActor` |
| Paquetes | Swift Tools 6.4 con `ApproachableConcurrency` | `nonisolated` |

En los paquetes hay que anotar el aislamiento.

## Reglas

- ViewModels y `AppRouter` que tocan UI: `@Observable`, y `@MainActor` en los ViewModels.
- Casos de uso y repositorios: `struct` `Sendable`.
- Estado mutable compartido fuera de la UI: `actor` (`OnboardingFileDataSource`).
- Trabajo pesado de CPU: `@concurrent`, solo si se ha medido la necesidad.
- Sin `DispatchQueue` ni `@unchecked Sendable` para callar errores.
- Después de un `await`, comprueba que el resultado sigue vigente (ruta actual, generación o sesión) y respeta `CancellationError`.

## Pruebas

Swift Testing para unitarias y XCUITest para los recorridos de interfaz. Cada target de producción modificado necesita al menos 80 % de cobertura de líneas.

Los esquemas de los paquetes solo tienen acción de pruebas cuando se ejecutan desde la carpeta del paquete:

```sh
cd DBDomain
rtk proxy xcodebuild test -scheme DBDomain \
  -destination 'platform=iOS Simulator,id=<UDID>' \
  -enableCodeCoverage YES -resultBundlePath "$TMPDIR/DBDomain.xcresult"
rtk proxy xcrun xccov view --report --only-targets "$TMPDIR/DBDomain.xcresult"
```

Esa ejecución puede crear un `Package.resolved` dentro del paquete. No lo subas.

La app y su interfaz se prueban desde la raíz:

```sh
rtk proxy xcodebuild test -workspace DevBro.xcworkspace -scheme DevBro \
  -destination 'platform=iOS Simulator,id=<UDID>'
```

## Cobertura medida el 11/12/2026

| Target | Líneas |
| --- | --- |
| `DBDomain` | 100 % |
| `DBDesignSystem` | 82,6 % |
| `DBData` | 81,6 % |
| `DBPresentation` | 81,5 % |
