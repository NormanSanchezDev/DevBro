# Exportar y revisar la documentación

El [exportador](../scripts/export_docc.py) compila el workspace con Xcode y usa el DocC del SDK instalado. Requiere RTK, Python 3 y una versión de Xcode compatible con los paquetes de DevBro. La exportación combinada usa una versión de DocC que incluya `merge`. Puedes consultar los subcomandos instalados con `rtk proxy xcrun docc --help`. [Distribuir documentación](https://developer.apple.com/documentation/xcode/distributing-documentation-to-other-developers)

## Comandos

Ejecuta los comandos desde la raíz del repositorio.

```sh
rtk proxy python3 .agents/skills/devbro-swift-docc-skill/scripts/export_docc.py DBDesignSystem
rtk proxy python3 .agents/skills/devbro-swift-docc-skill/scripts/export_docc.py DBCore --format html
rtk proxy python3 .agents/skills/devbro-swift-docc-skill/scripts/export_docc.py all --format both
```

| Alcance | Resultado |
| --- | --- |
| `DevBro`, `DBCore`, `DBData`, `DBDomain`, `DBDesignSystem` o `DBPresentation` | El módulo seleccionado. En formato `archive` produce `<módulo>.doccarchive`. |
| `all` | La app y los cinco paquetes. En formato `archive` produce `DevBro-Documentation.doccarchive` con índice común y los seis archivos individuales en `modules/`. |

`--format html` genera un sitio estático en `site/`. `--format both` entrega archivos DocC y sitio en la misma ejecución. Usa `--hosting-base-path /devbro` para preparar un sitio que se servirá bajo ese prefijo, o el valor por defecto para servirlo desde la raíz. Cada ejecución escribe en una carpeta nueva de `build/docc/`. Usa `--output <directorio>` para elegir otro directorio padre. Los logs de Xcode y DocC se guardan bajo `logs/`.

## Verificación

- El exportador usa `xcodebuild docbuild` con el workspace y el destino genérico de simulador iOS. La opción `--warnings-as-errors` convierte los diagnósticos de DocC en errores de compilación. Comprueba que cada módulo tenga su página raíz antes de combinarlo. Genera la variante web con `docc process-archive transform-for-static-hosting`. [Documentar apps, frameworks y paquetes](https://developer.apple.com/documentation/xcode/documenting-apps-frameworks-and-packages)
- Abre el `.doccarchive` en el visor de documentación de Xcode. Para el sitio web, sirve todo el directorio `site/` con un servidor HTTP desde la raíz o el prefijo elegido. Abre `/documentation/` para el índice combinado o `/documentation/<módulo en minúsculas>/` para la página de módulo. Comprueba que las páginas profundas, los datos y los recursos carguen directamente. [Servidor estático y rutas](https://developer.apple.com/documentation/xcode/distributing-documentation-to-other-developers)
- Verifica que los enlaces de las guías lleven a símbolos y artículos existentes. Conserva juntos los archivos generados y reporta la ruta de entrega y cualquier fallo del build.
