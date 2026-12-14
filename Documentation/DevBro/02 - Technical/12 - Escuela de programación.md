# Escuela de programación

La card "Aprende a programar" de Inicio abre la escuela a pantalla completa. Tiene seis cursos con cinco niveles cada uno. Cada nivel es una lección explicada por Teacher y un ejercicio.

## Recorrido

```
Escuela (6 cursos) → Camino (5 niveles) → Lección (Teacher) → Ejercicio → Camino con check
```

La navegación usa `SchoolRouter` y `SchoolRoute`; los destinos se construyen en `SchoolContainerView`. El código de las pantallas está en `DBPresentation/.../Flows/School/`.

## Currículo

Un JSON por curso en `DBData/Sources/DBData/Resources/Curriculum/`, con textos en español e inglés. Cada nivel define dificultad, tema, objetivos, ideas clave y el banco verificado de su ejercicio (`blueprint`).

Para cambiar contenido basta con editar el JSON. `SchoolDataTests` comprueba que haya cinco niveles por curso, los dos idiomas y que cada ejercicio se pueda resolver. No cambies el `id` de un nivel ya publicado: el progreso guardado depende de él.

## Lecciones guiadas

Un nivel con archivo `Curriculum/Guides/<id>.json` se muestra con `GuidedLessonView`. Hoy son los cinco de Fundamentos. El archivo tiene un `LessonGuide` en `en` y otro en `es`; ambos deben tener los mismos ids, soluciones y líneas de traza.

Las partes se muestran de una en una, y solo si la guía las tiene: definición y "Es como…", cómo funciona, ejemplos con ejecución paso a paso, "Compruébalo", retos y cierre.

Hay dos formas de responder:

| Interacción | Tipos de actividad | Se valida |
| --- | --- | --- |
| Elegir una opción | `complete`, `predict`, `decide`, `fix` | La opción correcta. `___` en el código se rellena con la elegida |
| Ordenar bloques en ranuras | `arrange` | El texto que queda en cada ranura |

Cada opción incorrecta necesita su `feedback`. El nivel se guarda con `CompleteLevelUseCase` cuando todos los retos están resueltos.

En estas lecciones Teacher no es necesario para aprender: aparece bajo "Explícamelo de otra forma" (`ExplainLevelUseCase`).

Para añadir una lección guiada a otra escuela: crea el archivo de la guía y quita `exercise` de su nivel en el JSON del curso.

## Perfil Teacher

En los niveles sin guía, `TeacherProfile` (DBCore) usa Foundation Models para generar en cada visita:

- una explicación de dos a cuatro frases,
- una analogía y un ejemplo,
- una escena de tres o cuatro dibujos elegidos de `TeacherSymbol`,
- una misión que introduce el ejercicio.

Recibe el tema, los objetivos, las ideas clave, el idioma y el nivel estimado por la evaluación de habilidades. No recibe las respuestas del ejercicio.

iOS 27 no permite generar imágenes desde código, así que la escena se dibuja con emojis (`LessonSymbol+Emoji.swift`). Si el modelo no está disponible o falla, `StartLessonUseCase` explica con las ideas clave del JSON y la pantalla lo avisa.

## Ejercicios y corrección

La IA no corrige. `ExerciseBuilder` toma una muestra aleatoria del banco del nivel y `ExerciseEvaluator` aprueba solo con todo correcto.

| Tipo | Acción | Se valida |
| --- | --- | --- |
| `order` | Tocar pasos en orden | Secuencia exacta |
| `classify` | Poner cada elemento en una categoría | Categoría de cada elemento |
| `choice` | Responder preguntas | Opción correcta de cada una |

## Progreso

- Un nivel se abre al completar el anterior. Los completados se pueden repetir.
- Se guarda primero en el dispositivo (`DevBro/school-progress.json`) con estado `pending`.
- `SyncLevelProgressUseCase` sube lo pendiente y baja lo remoto al abrir un camino.
- En Supabase: tabla `level_progress`, clave `(user_id, level_id)`, con RLS por dueño. La migración es `supabase/migrations/20261214000000_level_progress.sql`.

## Componentes del Design System

- `DBCardArtwork` y `DBArtworkTint`: fondo de cada curso en `DBComplexCard`.
- `DBLearningPath`: puntos en zigzag con estados completado, actual y bloqueado.
- `DBArrangeBoard`: bloques que se arrastran a ranuras, o se colocan tocando bloque y ranura.
- `DBCodeVisualizer`: código con colores; `highlightedLine` marca la línea en ejecución.
- `DBAnswerOptionCard`: con `outcome` muestra la respuesta como correcta o incorrecta.
- `DBChip`: escuela a la que pertenece la lección.
