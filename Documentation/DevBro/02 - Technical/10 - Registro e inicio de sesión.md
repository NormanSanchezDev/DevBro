# Registro e inicio de sesión

## Validación del correo

`EmailAddressRule` (dominio) devuelve el primer problema: vacío, sin `@`, dominio sin punto, 4 caracteres o menos, o formato no válido.

En Crear cuenta, además, `ValidateEmailDomainUseCase` pregunta por los registros MX del dominio (`EmailDomainRepositoryImpl`, con `dnssd`).

| Respuesta | Efecto |
| --- | --- |
| Tiene MX | Correcto |
| No existe, sin MX o MX nulo | «Ese dominio no recibe correos.» |
| Sin red o más de 3 s | No bloquea; si el envío falla, lo dice el popup |

Iniciar sesión solo comprueba el formato, para no bloquear cuentas existentes.

## Contraseña

`PasswordRequirement`: 8 caracteres, 1 mayúscula, 1 número y 1 carácter especial. `SignUpUseCase` rechaza las que no cumplen.

Supabase tiene su propia política (`supabase/config.jsonc` y el panel). Hoy exige 6 caracteres sin más reglas, así que las reglas anteriores solo se aplican en la app.

## Errores

Regla: solo los errores de un campo se ven en la pantalla. Todo lo demás sale en un diálogo.

| Caso | Dónde se muestra |
| --- | --- |
| Campo incorrecto | Debajo del campo, con el borde en rojo |
| Correo ya registrado | Debajo del correo. Con la confirmación por correo activada, Supabase responde con un usuario sin identidades y la app lo trata como correo registrado |
| Red, servidor o límite de envíos al crear la cuenta | Diálogo con «Reintentar» y «Cancelar» |
| Cualquier otro error o aviso | Diálogo con «Entendido» (`AppSessionViewModel.notice`) |

## Enlaces de Supabase

Supabase devuelve los errores en la query, en el fragmento (`#...`) o en ambos. La app lee los dos.

| Enlace | Resultado |
| --- | --- |
| `?code=` válido | Abre sesión |
| `error_code=otp_expired` | Diálogo «enlace vencido o usado» |
| `error=access_denied` sin `error_code` (se canceló en la página del proveedor) | No dice nada |
| Sin red o límite de peticiones | Diálogo con ese motivo |
| Confirmación que no abre sesión | Iniciar sesión, con diálogo. Pasa si se abre en otro dispositivo o si un reenvío rechazado cambió el verificador PKCE |
| Retorno de Google o Apple rechazado por otra causa | Diálogo «no pudimos verificar el enlace» |

Un enlace que llega antes de terminar el arranque, o mientras se guarda o se autentica, queda pendiente y se procesa después. Con la sesión abierta se ignora.

Para probarlo en el simulador, con la app abierta:

```sh
xcrun simctl openurl booted 'dev.normansanchez.devbro://auth/confirm#error=access_denied&error_code=otp_expired'
```

## Teclado

En Crear cuenta, mientras se escribe se ocultan los botones de otros proveedores y también «Crear cuenta» hasta que se puede pulsar, para no tapar los campos. El título y la descripción se mantienen y suben con el contenido al desplazar.

## Pruebas UI

iOS ofrece una contraseña segura al enfocar un campo nuevo. La prueba cierra esa hoja (botón `xmark`) antes de escribir.

`testExpiredLinkShowsADialogOnEveryAccessScreen` entrega un enlace vencido en arranque en frío, en Iniciar sesión y en Crear cuenta. `app.open(_:)` relanza la app, así que con la app abierta usa `XCUIDevice.shared.system.open(_:)`.
