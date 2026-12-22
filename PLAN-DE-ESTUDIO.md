# Plan de estudio: final de Gestión de Datos en 8 días

## Contexto

- **Examen:** martes 22 de diciembre de 2026 a las 19 h.
- **Replanificado el jueves 17 a la noche:** quedaron pendientes los dos últimos bloques del miércoles 16 y todo el jueves 17 (1 h 50 min en total). Para recuperarlos sin perder temas, se sumaron horas: **viernes 18: 2,5 h**, **sábado 19: 4 h**, **domingo 20: 3,5 h**, **lunes 21: 1,5 h** y **martes 22: 5 h** (de 9 a 16). Desde el viernes quedan unas **16,5 h**.
- **Aprobación:** mínimo **6 puntos y al menos un práctico correcto**. Hay dos V/F (+1 o −1 cada uno), dos desarrollos y dos prácticos (2 puntos cada uno). Seguir la hoja para saber qué justificar, cuántos renglones usar y qué dialecto pide el ejercicio. Cuando se escribe código, indicar el motor.
- **Material de trabajo:** [resumen unificado en PDF](01-resumen-unificado/Resumen-final-GDD.pdf) o [Markdown](01-resumen-unificado/Resumen-final-GDD.md). Cada capítulo reúne teoría, enunciados y correcciones del tema. El **machete está en la págs. 78–79** y el [índice de corrección de simulacros](01-resumen-unificado/Resumen-final-GDD.md#10-simulacros-repaso-y-fuentes) en la **pág. 77**.

## Qué priorizar para aprobar según la frecuencia

El plan combina el **recuento aproximado original de 2018–2024** con un **recuento de 16 mesas de 2025–2026**. En la muestra nueva cada tema cuenta una vez por mesa, aunque se pregunte en varios puntos. Los subtotales de temas pueden superponerse. [Detalle por mesa, criterios y fuentes](06-fuentes-actualizacion/recuento-2025-2026.md)

| Tema | 2018–2024 (aprox.) | 2025–2026 | Prioridad | Qué conviene practicar |
| --- | --- | --- | --- | --- |
| **Consultas SQL** | ~28 de 33 | **16 de 16** | **1** | Escribir, analizar y reescribir consultas. Practicar LEFT JOIN, agregación, autojoin, multiplicación de filas, TOP de ambos extremos y numeración en ANSI SQL |
| **Integridad y objetos de BD** | ~20 de 33 | **13 de 16** | **1** | CHECK vs. trigger, cascada con INSTEAD OF y regla por grupo con AFTER. En cuatro mesas hubo un práctico de borrado o validación por trigger |
| **Transacciones, ACID y concurrencia** | ~25 de 33 | **8 de 16** | **1** | Anomalías, aislamiento, bloqueos y dibujar un deadlock paso a paso |
| **Hashing, árbol B/B+ e índices** | ~17 de 33 | **7 de 16** | **1** | Igualdad vs. rango, split y fusión, y cuándo conviene un índice |
| **Dos objetos para brindar seguridad** | Dentro de objetos de BD | **3 de 16** | **1** | Preparar el Desarrollo 13 completo. Salió como desarrollo las tres veces, incluida cada mesa elegida como simulacro |
| **Ordenamiento y complejidad** | ~8 de 33 | **8 de 16** | **2** | Estabilidad y complejidad para V/F. Tener listo un desarrollo de Quick Sort o Merge Sort. Tres mesas lo pidieron como desarrollo. El 15/12/2026 pidieron explicar tres métodos |
| **Árboles: ABB, barridos y representación** | ~9 de 33 | **6 de 16** | **2** | Barrido simétrico, completo vs. lleno según la cátedra y representación en vector |
| **Grafos** | ~8 de 33 | **4 de 16** | **2** | Definición, clasificación, representación y uso |
| **OLTP, OLAP, DW, modelo estrella y ETL** | ~10 de 33 | **3 de 16** | **2** | Respuestas breves sobre modelo estrella y ETL/staging |
| **Huffman** | ~7 de 33 | **4 de 16** | **3** | V/F sobre códigos, profundidad y cantidad de nodos. Hubo además una mesa con un V/F de compresión general |
| **JOIN como concepto, arquitectura ANSI/DBMS y plan de ejecución** | ~3–5 de 33 | **5 de 16** en conjunto | **3** | Repasar definiciones. Plan de ejecución se pidió como desarrollo en dos mesas y se practica el viernes junto con índices |
| **Checksum, Data Mining y snapshot** | Sin recuento propio | **Checksum: 2 de 16. Data Mining y snapshot: 1 de 16 cada uno** | **3** | Tener una definición y un ejemplo por tema para sumar un desarrollo si aparece |

**Consignas que se repetían en la muestra original:** Persona y su abuelo paterno (2 veces en 2024), TOP 5 de países con el mismo multiple choice (3 veces), CHECK vs. trigger (4 veces) y comparación de hashing con árbol B (~5 veces). **Usuarios/Ingresos** aparece en marzo de 2018, septiembre de 2025 y diciembre de 2026. **Carreras/Caballos** con puestos consecutivos aparece en septiembre de 2019 y febrero de 2026, y en julio de 2026 volvió con una regla distinta por carrera. [Fuentes por mesa](06-fuentes-actualizacion/README.md) · [Práctica de SQL con finales](01-resumen-unificado/Resumen-final-GDD.md#práctica-de-sql-con-finales)

## Estrategia para aprobar

- **Puntaje:** dos desarrollos y un práctico correctos suman 6. Dos prácticos y un desarrollo también. Apuntamos a resolver los cuatro puntos de 2 y usamos los V/F cuando tenemos seguridad.
- **Práctica:** resolver en papel durante el tiempo indicado, anotar el motor y justificar donde se pida. Para los simulacros, usar los [enunciados preparados para practicar](03-finales/enunciados/Simulacros-2026.md) y consultar el índice de corrección del capítulo 10 al terminar.
- **Corrección:** anotar cada error con su causa: consigna, cardinalidad, sintaxis, bloqueo o definición. Rehacer el punto sin leer la solución. Desconfiar de un SQL que funciona con una fila y falla al repetir usuarios, hijos o coincidencias.

## Calendario día por día

Seguí las filas de tu día de arriba abajo. Las páginas corresponden a la edición del PDF organizada por tema. En los bloques de práctica, resolvé primero y abrí la página de corrección al terminar.

### Martes 15 — SQL base (1,5 h) · hecho

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 15 min | Leer | Leé cómo es el examen en **pág. 2** y «SQL en pocas líneas» en **págs. 78–79**. Fijá qué representa cada fila del resultado y cuándo se restringen las subconsultas |
| 30 min | Leer y resolver | **págs. 3–5 (capítulo 1).** LEFT JOIN, filtro en ON vs. WHERE y COUNT. Hacé los MC 2 y 4 en **págs. 6–7**. Corregí en **págs. 8–9** |
| 30 min | Final | Resolvé el 3.a del [03/03/2026](03-finales/recopilatorio/2026/final-2026-03-03.jpg) en **págs. 12–13**. Probá con 2 materiales y 3 productos antes de leer la resolución. Repetí el patrón con el MC 3 de **pág. 7** y corregí en **págs. 8–9** |
| 15 min | Final | Resolvé el 3.b del [19/05/2026](03-finales/recopilatorio/2026/final-2026-05-19.jpg) en **pág. 16**. Probá qué pasa con menos de diez claves positivas y corregí debajo de la consigna |

### Miércoles 16 — Transacciones y concurrencia · hecho en parte

Se hicieron la lectura del capítulo 2 (págs. 26–28) y los ejercicios 1 a 4 de págs. 28–30. **Los dos bloques que quedaron (3.b del 03/03/2026 y V/F 51 a 53) pasan al viernes 18.**

### Jueves 17 — Integridad y objetos de BD · pendiente

No se llegó a estudiar. **Todo el bloque (capítulo 3, plantillas de trigger, 3.a del 15/12/2026 y desarrollos 13 y 10) pasa al viernes 18.**

### Viernes 18 — Cierre de concurrencia, integridad y objetos, y comienzo de acceso a datos (2,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 10 min | Final (pendiente del 16) | Para el 3.b del [03/03/2026](03-finales/recopilatorio/2026/final-2026-03-03.jpg), usá **pág. 30**. Antes de corregir, compará REPEATABLE READ con el caso SERIALIZABLE del ejercicio 1 |
| 10 min | V/F (pendiente del 16) | Hacé los V/F 51 a 53 en **pág. 31**. Dibujá de memoria el cuadro de aislamiento y resolvé el 3.a del [19/05/2026](03-finales/recopilatorio/2026/final-2026-05-19.jpg) en **pág. 31** |
| 35 min | Leer (del 17) | Leé **págs. 33–35 (capítulo 3)** de corrido: permisos e integridad, vistas, procedimientos, CHECK y triggers. Anotá qué problema resuelve cada objeto, con un ejemplo |
| 20 min | Escribir (del 17) | **págs. 36–37**. Mirá las plantillas de AFTER e INSTEAD OF y escribilas de memoria. Para INSERT, UPDATE y DELETE, anotá qué contienen inserted y deleted. Comprobalo en **págs. 34–35** |
| 10 min | Pausa | |
| 15 min | Práctica (del 17) | Resolvé el **3.a del 15/12/2026** (varias opciones de triggers, **pág. 37**). Si te queda tiempo, seguí con los V/F 32 a 39 en **págs. 41–43** |
| 20 min | Desarrollo (del 17) | Explicá dos objetos que sirven para dar seguridad y cómo se preserva la integridad con constraints y triggers. Corregí con los desarrollos 13 y 10 en **págs. 42–43** |
| 30 min | Leer y dibujar (acceso a datos, 1.ª parte) | Leé **págs. 49–52 (capítulo 4)**: árbol B/B+, hashing, igualdad y rango. Dibujá un split y una fusión con el [apunte de acceso a datos](06-fuentes-actualizacion/cursada/acceso-a-datos-1c-2024.pdf). Si no llegás a dibujar, el dibujo pasa al primer bloque del sábado |

### Sábado 19 — Cierre de acceso a datos, SQL a fondo y triggers (4 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 15 min | V/F (acceso a datos, 2.ª parte) | Hacé los **V/F 22 a 31** en **págs. 52–53**. Explicá en una línea qué es una colisión y por qué B+ permite recorrer un rango |
| 30 min | Desarrollo (acceso a datos) | Compará hashing y árbol B/B+, explicá split y fusión y describí cuándo conviene un índice y qué buscar en el plan de ejecución. Para los últimos dos usá el 2.a y el 2.b del [24/02/2026](03-finales/recopilatorio/2026/final-2026-02-24.jpg). Corregí con los desarrollos 1, 14 y 17 en **págs. 53–54** |
| 10 min | Pausa | |
| 20 min | Leer | Consultá la **tabla ANSI SQL/T-SQL de pág. 4** y hacé el **3.b del 15/12/2026** en **págs. 16–17**. Probá con dos nombres iguales. Para repasar LEFT JOIN y COUNT, usá los MC 2 a 4 en **págs. 6–7** |
| 50 min | Hacer | Resolvé la vista de último ingreso del [final de septiembre de 2025](03-finales/recopilatorio/2025/final-2025-09-25.jpg) y la consulta sin subselects del [09/12/2025, práctica](03-finales/recopilatorio/2025/final-2025-12-09-practica.jpg). En **págs. 9–11** están las consignas, sus modelos y las resoluciones. Probá con usuarios y alumnos sin coincidencias |
| 20 min | Final | Hacé los puntos 3.a y 3.b de Persona en **págs. 11–13**. Usá la consulta del 10/12/2024 para comparar JOIN interno y LEFT JOIN |
| 10 min | Pausa | |
| 20 min | Leer | Repasá las plantillas de trigger en **págs. 36–37** y el ejercicio T-SQL 4 en **págs. 44–46**. Pensá cómo validar el estado de la tabla después de UPDATE o DELETE |
| 50 min | Triggers | Escribí el 3.a del [30/07/2024](<03-finales/recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) (borrado en cascada) y el 3.b del [17/12/2024](<03-finales/recopilatorio/2024/final 17-12-24.JPG>) (restricción de laboratorios). Probá una sentencia que afecte varias filas. Corregí el 3.a en **pág. 40** y el 3.b en **pág. 41** |
| 15 min | Margen | Completar la corrección y anotar los dos errores que más se repitieron. Si el viernes quedaron los V/F 32 a 39 sin hacer, hacelos acá |

### Domingo 20 — Repaso cruzado, teoría de respaldo y simulacro 1 (3,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 30 min | Repaso cruzado | Como los capítulos 2 a 4 se vieron comprimidos, antes del simulacro: dibujá de memoria el cuadro de aislamiento y la compatibilidad S/X (**págs. 26–28**), escribí una plantilla de trigger AFTER sin mirar (**págs. 36–37**) y decí en voz alta hashing vs. árbol B/B+ (**págs. 53–54**). Corregí solo lo que falle |
| 40 min | Leer | **págs. 74–75 (capítulo 9).** Repasá modelo estrella, hechos y dimensiones, Data Mining y ETL. Anotá una definición y un ejemplo para checksum (**págs. 70–72**) y snapshot (**págs. 33–35**) |
| 20 min | Desarrollo | Explicá modelo estrella, qué detecta un checksum y para qué sirve Data Mining, con un ejemplo de cada uno. Corregí con **págs. 74–75** y con los desarrollos 15 y 16 en **págs. 71–72** y **págs. 75–76** |
| 10 min | Pausa | |
| 1 h 20 min | **Simulacro 1** | Resolver completo el [final de diciembre de 2026](03-finales/enunciados/Simulacros-2026.md#diciembre-de-2026--usuarios-e-ingresos). Tener a mano solo el enunciado durante el simulacro |
| 30 min | Corrección | Usá la **pág. 77** como índice para corregir los V/F, los desarrollos 13 y 14 y los dos prácticos. Registrá el puntaje y cuántos prácticos están completos |

### Lunes 21 — Recuperar errores y repasar árboles y grafos (1,5 h)

Si el simulacro dio **menos de 6 o ningún práctico correcto**, usá los mismos bloques de 35 y 25 min para rehacer los prácticos fallados o repetir un ejercicio del mismo patrón. Conservá los dos bloques cortos de teoría.

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 35 min | Repasar | Rehacé el práctico más flojo. Si los dos salieron, usá **págs. 59–63** para repasar completo y lleno, barridos de ABB e implementación en vector |
| 25 min | Leer | Leé **págs. 55–57**. Explicá el concepto y la clasificación, y armá una matriz y una lista de adyacencia con el mismo grafo |
| 15 min | V/F | Hacé los V/F 1 y 5 a 13, repartidos entre grafos (**págs. 56–57**) y árboles (**págs. 64–66**). Repasá Huffman y sus símbolos distintos en **págs. 67–68** |
| 15 min | Desarrollo | Explicá grafos y representación y corregí con el desarrollo 5 de **págs. 57–58**, o repetí el desarrollo que quedó más flojo en el simulacro |

### Martes 22 — Simulacro 2 y repaso final (5 h, de 9 a 16; examen a las 19)

| Horario | Qué | Detalle |
| --- | --- | --- |
| 9:00–10:20 | **Simulacro 2** | Resolver completo el [final del 28/07/2026](03-finales/enunciados/Simulacros-2026.md#28-de-julio-de-2026--carreras-y-caballos). En 3.a calcular las filas y los totales antes de elegir una opción |
| 10:20–11:00 | Corrección | Corregí con el índice del simulacro del 28/07 en **pág. 77**. Verificá ambos prácticos y reescribí los pasos fallados |
| 11:15–12:15 | Repaso breve y pausa | 45 min de repaso: escribí un desarrollo de Quick Sort o Merge Sort (20 min, **págs. 62–64**), hacé V/F de estabilidad y complejidad (10 min, **págs. 64–66**) y repasá Huffman (15 min, **págs. 67–68**). Si un práctico quedó flojo, usá parte del bloque para rehacerlo. Pausa de 15 min |
| 12:15–13:00 | Hoja de errores | Rehacer los dos errores de mayor puntaje. Revisar cardinalidad, casos sin coincidencia y disparo del trigger por sentencia |
| 13:00–14:00 | Almuerzo |  |
| 14:00–15:30 | Repaso | Empezá por el **machete de págs. 78–79**. De memoria, explicá hashing y árbol B/B+, ACID, dos objetos de seguridad y cuándo conviene un índice. Dibujá el interbloqueo y corregí en **pág. 30**. Terminá con los V/F fallados |
| 16:00 | Fin | Comer, descansar e ir al examen |

### Finales: cuándo y cuáles

| Final | Cuándo | Qué hacer |
| --- | --- | --- |
| 03/03/2026 y 19/05/2026 | Martes 15 y viernes 18 | Envíos y claves positivas en **págs. 12–13** y **pág. 16**. Interbloqueo y saldo en **págs. 30–31** |
| 24/02/2026 | Sábado 19 | Plan de ejecución, split y fusión. Desarrollos 14 y 17 |
| Septiembre de 2025 y 09/12/2025 | Sábado 19 | Último ingreso y agregación sin subconsultas |
| 30/07/2024 y 17/12/2024 | Sábado 19 | Triggers de cascada y de validación como práctica previa |
| [15/12/2026](03-finales/recopilatorio/2026/final-2026-12-15.jpg) | Viernes 18 y sábado 19 | Opciones múltiples de triggers (**pág. 37**) y numeración de países en ANSI SQL (**págs. 16–17**) |
| **Diciembre de 2026** | **Domingo 20** | **Simulacro 1 completo.** Índice de corrección en **pág. 77** |
| **28/07/2026** | **Martes 22** | **Simulacro 2 completo.** Índice de corrección en **pág. 77** |

## Cómo verificamos que vamos bien

- **Domingo 20:** objetivo de 6 o más y al menos un práctico correcto. Registrar si el error vino del SQL, del trigger o de una respuesta de teoría incompleta.
- **Lunes 21:** rehacer el punto que falló sin mirar el código. Poder explicar qué fila conserva el LEFT JOIN y qué tabla dispara el trigger.
- **Martes 22:** apuntar a que los dos prácticos del simulacro 2 estén bien. Poder explicar en menos de tres minutos árbol B/B+, seguridad, ACID, índices y deadlock.

## Material en el repo

- [Índice de corrección de simulacros](01-resumen-unificado/Resumen-final-GDD.md#10-simulacros-repaso-y-fuentes).
- [Índice de fuentes de la actualización](06-fuentes-actualizacion/README.md), con fotos originales de los finales, extractos del chat, apuntes de cursada y recopilatorios.
- [Finales 2024 resueltos](03-finales/resueltos/) para practicar variantes de SQL, triggers y concurrencia.
