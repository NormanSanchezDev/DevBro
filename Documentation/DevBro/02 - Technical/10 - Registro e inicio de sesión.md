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

| Caso | Dónde se muestra |
| --- | --- |
| Campo incorrecto | Debajo del campo, con el borde en rojo |
| Correo ya registrado | Debajo del correo, cuando Supabase lo informa. Con la confirmación por correo activada no lo informa |
| Red o servidor al crear la cuenta | Popup con «Reintentar» y «Cancelar» |
| Google o Apple al crear la cuenta | Popup con «Entendido» |
| Iniciar sesión | Pantalla de error |

## Teclado

En Crear cuenta, mientras se escribe se ocultan los botones de otros proveedores y también «Crear cuenta» hasta que se puede pulsar, para no tapar los campos. El título y la descripción se mantienen y suben con el contenido al desplazar.

## Pruebas UI

iOS ofrece una contraseña segura al enfocar un campo nuevo. La prueba cierra esa hoja (botón `xmark`) antes de escribir.
