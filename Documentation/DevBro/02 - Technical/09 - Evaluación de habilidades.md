# Evaluación de habilidades

Evaluación de Software Engineering independiente del lenguaje. La puntuación y el nivel son deterministas y salen solo del banco revisado. La IA redacta la explicación del resultado y no cambia ningún número.

## Recorrido

Cada fase empieza con un popup de la mascota que explica qué se evalúa. El botón "Comenzar fase" guarda `OnboardingProgress.introducedPhase`, así que no se repite al relanzar. Solo la introducción de la Fase 1 lleva Cancelar, que descarta el borrador de onboarding y vuelve a Welcome con la pila vacía.

El progreso se muestra como "Fase 1 · Pregunta 4 de 8" y el contador reinicia en cada fase. Las respuestas son tarjetas A–D (`DBAnswerOptionCard`). La instrucción dice si se marca una o varias, y "Continuar" se activa con al menos una.

```text
Banco (DBData) → StartAssessment → AnswerAssessment → CompleteAssessment
  → registro local (pending) → pantalla de resultado → registro de cuenta
  → SyncAssessments → developer_assessments (Supabase) → synced
```

- La sesión en curso vive en `OnboardingProgress.assessment` y se guarda tras cada respuesta.
- El registro completado se guarda **antes** de salir del quiz. Si la escritura falla, la pantalla no avanza.
- `record.id == session.id`, así que completar o subir dos veces no duplica nada.
- Los registros locales nunca se borran, tampoco después de subirlos.

## Preguntas y adaptación

Áreas (`KnowledgeArea`): 12. Cada pregunta tiene 4 opciones y entre 1 y 3 correctas. Una pregunta de selección múltiple solo cuenta si se marcan exactamente todas las correctas, sin puntuación parcial.

| Fase | Preguntas | Áreas | Dificultad base |
| --- | --- | --- | --- |
| 1. Fundamentos | 8 | Fundamentals, DSA, OOP, Paradigms | introductory |
| 2. Diseño | 8 | Principles, Patterns, Architecture, Testing | intermediate |
| 3. Avanzada | 8 | Concurrency, DSA, Data, Architecture | intermediate |
| 4. Criterio | 4 | Systems Design, Engineering Practices | advanced |

- Dos preguntas por área. La segunda sube un nivel si se acertó la primera y baja uno si se falló.
- Si no queda ninguna sin usar en esa dificultad, se toma la más cercana, primero la inferior.
- Entre candidatas elige la semilla de la sesión, así que reanudar muestra la misma pregunta.

La evaluación solo puede terminar antes al cerrar una fase:

| Tras la fase | Termina si |
| --- | --- |
| 1 | hay 2 aciertos o menos |
| 2 | el acierto en preguntas intermediate o superiores es menor del 40 % |
| 3 | no hay ningún acierto advanced |

## Puntuación

Cada respuesta pesa su dificultad (1, 2 o 3) multiplicada por el factor del área en la dimensión. La puntuación de la dimensión es el porcentaje de peso ganado.

| Dimensión | Peso en el total | Áreas (factor) |
| --- | --- | --- |
| Fundamentals | 20 | Fundamentals 1, OOP 1, Paradigms 1, DSA 0.5 |
| Problem Solving | 25 | DSA 1, Fundamentals 0.5, Concurrency 0.5, Testing 0.5 |
| Software Design | 20 | Principles 1, Patterns 1, OOP 0.5, Testing 0.5 |
| Architecture & Systems | 25 | Architecture 1, Systems 1, Data 1, Concurrency 0.5 |
| Engineering Judgment | 10 | Practices 1, Systems 0.5 |

Una dimensión o un área sin preguntas queda **no evaluada**. No cuenta como cero y el total pondera solo las dimensiones evaluadas.

## Nivel

El nivel exige evidencia mínima por dimensión. El total por sí solo no basta.

| Nivel | Requisitos |
| --- | --- |
| junior | Fundamentals ≥ 50 y total ≥ 35 |
| midLevel | junior, Fundamentals ≥ 65, Design ≥ 55, Problem Solving ≥ 50, total ≥ 55, 4 aciertos intermediate o superiores, 16 respuestas |
| senior | midLevel, Architecture ≥ 70, Judgment ≥ 60, Design ≥ 70, total ≥ 75, 6 aciertos advanced, 28 respuestas |
| beginner | el resto |

- Confianza: `high` con 28 respuestas, `medium` con 16 o más, `low` con menos.
- Fortalezas: áreas con 70 o más. Mejoras: áreas evaluadas con menos de 60.
- Temas recomendados: los temas de las preguntas falladas.

Los umbrales son **provisionales** hasta calibrarlos con intentos reales. Todos los números de adaptación y puntuación están en `AssessmentRules`, salvo los umbrales de nivel, en `SeniorityClassifier`.

## Contratos de dominio

| Protocolo | Garantía | Implementación |
| --- | --- | --- |
| `QuestionBankRepository` | Devuelve solo preguntas válidas. | `BankQuestionRepository` |
| `AssessmentRepository` | Guarda o actualiza por id y nunca borra. | `AssessmentRepositoryImpl` |
| `AssessmentRemoteRepository` | `submit` es idempotente y solo termina cuando la cuenta tiene el registro. | `AssessmentRemoteRepositoryImpl` |
| `AssessmentInsightRepository` | Redacta texto sin tocar la puntuación. | `BroIntelligenceInsightRepository` |

`AssessmentResult` lleva `assessmentID`, `assessmentVersion`, `estimatedLevel`, `overallScore`, `confidence`, `completedAt`, `dimensions`, `knowledgeAreas`, `recommendedLearningTopics` e `insight` (opcional). `AssessmentRecord` añade las respuestas, `ownerID` y `syncStatus`.

## Cuenta y sincronización

- Al registrarse, el resultado sin dueño se reserva para la cuenta pendiente. Otra cuenta no puede llevárselo.
- Un resultado sin dueño se asocia a la cuenta existente que inicia sesión y se conserva su historial.
- La subida no bloquea la navegación. Se lanza en cada autenticación y al volver a primer plano.
- Si la subida o la verificación fallan, el registro sigue `pending`.

La tabla está en `supabase/migrations/20261212000000_developer_assessments.sql`, con RLS para que cada cuenta solo lea e inserte sus filas. Hay que aplicarla con `supabase db push`.

## Banco de preguntas

Un archivo por área en `DBData/Sources/DBData/Resources/AssessmentBank/`. Cada área tiene 7 preguntas: 2 de dificultad 1, 3 de dificultad 2 y 2 de dificultad 3.

```json
{
  "id": "…",
  "difficulty": 1,
  "topic": "…",
  "correct": ["a"],
  "code": "Java opcional",
  "en": { "statement": "…", "context": "…", "options": ["…", "…", "…", "…"], "explanation": "…" },
  "es": { "statement": "…", "context": "…", "options": ["…", "…", "…", "…"], "explanation": "…" }
}
```

- `statement` dice qué hay que responder. `context` es obligatorio: da el escenario sin delatar la respuesta.
- `code` es Java corto, salvo en preguntas sobre un lenguaje concreto. Compila y ejecuta cada fragmento antes de publicarlo.
- `correct` es una lista. Cada área tiene una pregunta de selección múltiple en dificultad 2.
- La versión actual del banco es `2.0`.

El repositorio descarta las preguntas inválidas o duplicadas. Si cambias preguntas, sube la versión en `BankQuestionRepository`: una sesión a medias de otra versión empieza de nuevo.

## Recuperación

| Caso | Comportamiento |
| --- | --- |
| Apple Intelligence no disponible | El resultado se muestra sin texto personalizado. |
| Banco ilegible | Mensaje con reintento. No se puntúa. |
| App cerrada a mitad | Reanuda en la misma pregunta. |
| Archivo local dañado | Se aparta en cuarentena y no se sobrescribe. |

Repetir la evaluación a petición del usuario todavía no existe.
