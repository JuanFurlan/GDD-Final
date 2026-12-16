# Plan de estudio: final de Gestión de Datos en 8 días

## Contexto

- **Examen:** martes 22 de diciembre de 2026 a las 19 h. Tenemos **1,5 h por día de semana**, **3 h el sábado y el domingo** y **5 h de estudio el martes 22**, dentro de la franja de 9 a 16. En total, unas **18,5 h**.
- **Aprobación:** mínimo **6 puntos y al menos un práctico correcto**. Hay dos V/F (+1 o −1 cada uno), dos desarrollos y dos prácticos (2 puntos cada uno). Seguir la hoja para saber qué justificar, cuántos renglones usar y qué dialecto pide el ejercicio. Cuando se escribe código, indicar el motor.
- **Material de trabajo:** [resumen unificado en PDF](01-resumen-unificado/Resumen-final-GDD.pdf) o [Markdown](01-resumen-unificado/Resumen-final-GDD.md). Cada capítulo reúne teoría, enunciados y correcciones del tema. El **machete está en la pág. 85** y el [índice de corrección de simulacros](01-resumen-unificado/Resumen-final-GDD.md#10-simulacros-repaso-y-fuentes) en la **pág. 83**.

## Qué priorizar para aprobar según la frecuencia

El plan combina el **recuento aproximado original de 2018–2024** con un **recuento nuevo de 15 mesas de 2025–2026**. En la muestra nueva cada tema cuenta una vez por mesa, aunque se pregunte en varios puntos. Los subtotales de temas pueden superponerse. [Detalle por mesa, criterios y fuentes](06-fuentes-actualizacion/recuento-2025-2026.md)

| Tema | 2018–2024 (aprox.) | 2025–2026 | Prioridad | Qué conviene practicar |
| --- | --- | --- | --- | --- |
| **Consultas SQL** | ~28 de 33 | **15 de 15** | **1** | Escribir, analizar y reescribir consultas. Practicar LEFT JOIN, agregación, autojoin, multiplicación de filas y TOP de ambos extremos |
| **Integridad y objetos de BD** | ~20 de 33 | **12 de 15** | **1** | CHECK vs. trigger, cascada con INSTEAD OF y regla por grupo con AFTER. En cuatro mesas hubo un práctico de borrado o validación por trigger |
| **Transacciones, ACID y concurrencia** | ~25 de 33 | **8 de 15** | **1** | Anomalías, aislamiento, bloqueos y dibujar un deadlock paso a paso |
| **Hashing, árbol B/B+ e índices** | ~17 de 33 | **7 de 15** | **1** | Igualdad vs. rango, split y fusión, y cuándo conviene un índice |
| **Dos objetos para brindar seguridad** | Dentro de objetos de BD | **3 de 15** | **1** | Preparar el Desarrollo 13 completo. Salió como desarrollo las tres veces, incluida cada mesa elegida como simulacro |
| **Ordenamiento y complejidad** | ~8 de 33 | **7 de 15** | **2** | Estabilidad y complejidad para V/F. Tener listo un desarrollo de Quick Sort o Merge Sort. Dos mesas pidieron explicar un método |
| **Árboles: ABB, barridos y representación** | ~9 de 33 | **5 de 15** | **2** | Barrido simétrico, completo vs. lleno según la cátedra y representación en vector |
| **Grafos** | ~8 de 33 | **4 de 15** | **2** | Definición, clasificación, representación y uso |
| **OLTP, OLAP, DW, modelo estrella y ETL** | ~10 de 33 | **3 de 15** | **2** | Respuestas breves sobre modelo estrella y ETL/staging |
| **Huffman** | ~7 de 33 | **4 de 15** | **3** | V/F sobre códigos, profundidad y cantidad de nodos. Hubo además una mesa con un V/F de compresión general |
| **JOIN como concepto, arquitectura ANSI/DBMS y plan de ejecución** | ~3–5 de 33 | **5 de 15** en conjunto | **3** | Repasar definiciones. Plan de ejecución se pidió como desarrollo en dos mesas y se practica el viernes junto con índices |
| **Checksum, Data Mining y snapshot** | Sin recuento propio | **1 mesa cada uno** | **3** | Tener una definición y un ejemplo por tema para sumar un desarrollo si aparece |

**Consignas que se repetían en la muestra original:** Persona y su abuelo paterno (2 veces en 2024), TOP 5 de países con el mismo multiple choice (3 veces), CHECK vs. trigger (4 veces) y comparación de hashing con árbol B (~5 veces). **Usuarios/Ingresos** aparece en marzo de 2018, septiembre de 2025 y diciembre de 2026. **Carreras/Caballos** con puestos consecutivos aparece en septiembre de 2019 y febrero de 2026, y en julio de 2026 volvió con una regla distinta por carrera. [Fuentes por mesa](06-fuentes-actualizacion/README.md) · [Práctica de SQL con finales](01-resumen-unificado/Resumen-final-GDD.md#práctica-de-sql-con-finales)

## Estrategia para aprobar

- **Puntaje:** dos desarrollos y un práctico correctos suman 6. Dos prácticos y un desarrollo también. Apuntamos a resolver los cuatro puntos de 2 y usamos los V/F cuando tenemos seguridad.
- **Práctica:** resolver en papel durante el tiempo indicado, anotar el motor y justificar donde se pida. Para los simulacros, usar los [enunciados preparados para practicar](03-finales/enunciados/Simulacros-2026.md) y consultar el índice de corrección del capítulo 10 al terminar.
- **Corrección:** anotar cada error con su causa: consigna, cardinalidad, sintaxis, bloqueo o definición. Rehacer el punto sin leer la solución. Desconfiar de un SQL que funciona con una fila y falla al repetir usuarios, hijos o coincidencias.

## Calendario día por día

Seguí las filas de tu día de arriba abajo. Las páginas corresponden a la edición del PDF organizada por tema. En los bloques de práctica, resolvé primero y abrí la página de corrección al terminar.

### Martes 15 — SQL base (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 15 min | Leer | Leé cómo es el examen en **pág. 2** y «SQL en pocas líneas» en **pág. 85**. Fijá qué representa cada fila del resultado y cuándo se restringen las subconsultas |
| 30 min | Leer y resolver | **págs. 3–4 (capítulo 1).** LEFT JOIN, filtro en ON vs. WHERE y COUNT. Hacé los MC 2 y 4 en **págs. 6–7**. Corregí en **pág. 8** |
| 30 min | Final | Resolvé el 3.a del [03/03/2026](03-finales/recopilatorio/2026/final-2026-03-03.jpg) en **pág. 13**. Probá con 2 materiales y 3 productos antes de leer la resolución. Repetí el patrón con el MC 3 de **pág. 6** y corregí en **pág. 8** |
| 15 min | Final | Resolvé el 3.b del [19/05/2026](03-finales/recopilatorio/2026/final-2026-05-19.jpg) en **pág. 17**. Probá qué pasa con menos de diez claves positivas y corregí debajo de la consigna |

### Miércoles 16 — Transacciones y concurrencia (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 40 min | Leer | Leé **págs. 29–31 (capítulo 2)** de corrido: ACID, anomalías, aislamiento, bloqueos S/U/X e interbloqueo. Usá el ejemplo del desarrollo 3 en **pág. 36** |
| 30 min | Hacer | **págs. 32–33, ejercicios 1 a 4.** Marcá cuándo cada sesión toma y libera S, y cuándo necesita X. Corregí en **pág. 33** |
| 10 min | Final | Para el 3.b del [03/03/2026](03-finales/recopilatorio/2026/final-2026-03-03.jpg), usá **pág. 34**. Antes de corregir, compará REPEATABLE READ con el caso SERIALIZABLE del ejercicio 1 |
| 10 min | V/F | Hacé los V/F 51 a 53 en **pág. 35**. Dibujá de memoria el cuadro de aislamiento y resolvé el 3.a del [19/05/2026](03-finales/recopilatorio/2026/final-2026-05-19.jpg) en **pág. 35** |

### Jueves 17 — Integridad y objetos de BD (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 35 min | Leer | Leé **págs. 37–39 (capítulo 3)** de corrido: permisos e integridad, vistas, procedimientos, CHECK y triggers. Anotá qué problema resuelve cada objeto, con un ejemplo |
| 20 min | Escribir | **pág. 41**. Mirá las plantillas de AFTER e INSTEAD OF y escribilas de memoria. Para INSERT, UPDATE y DELETE, anotá qué contienen inserted y deleted. Comprobalo en **pág. 39** |
| 15 min | V/F | Hacé los **V/F 32 a 39** de **págs. 45–46** con las respuestas tapadas. Justificá con un ejemplo de regla de una fila y otro que necesita consultar varias |
| 20 min | Desarrollo | Explicá dos objetos que sirven para dar seguridad y cómo se preserva la integridad con constraints y triggers. Corregí con los desarrollos 13 y 10 en **pág. 46** |

### Viernes 18 — Acceso a datos (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 45 min | Leer y dibujar | Leé **págs. 54–57 (capítulo 4)**: árbol B/B+, hashing, igualdad y rango. Dibujá un split y una fusión con el [apunte de acceso a datos](06-fuentes-actualizacion/cursada/acceso-a-datos-1c-2024.pdf) |
| 15 min | V/F | Hacé los **V/F 22 a 31** en **pág. 58**. Explicá en una línea qué es una colisión y por qué B+ permite recorrer un rango |
| 30 min | Desarrollo | Compará hashing y árbol B/B+, explicá split y fusión y describí cuándo conviene un índice y qué buscar en el plan de ejecución. Para los últimos dos usá el 2.a y el 2.b del [24/02/2026](03-finales/recopilatorio/2026/final-2026-02-24.jpg). Corregí con los desarrollos 1, 14 y 17 en **pág. 59** |

### Sábado 19 — SQL a fondo y triggers (3 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 20 min | Leer | Poné en palabras qué representa cada fila y dónde va el filtro. Leé la consulta 6 sobre clientes en **pág. 22** y rehacé los MC 2 a 4 en **págs. 6–7** |
| 50 min | Hacer | Resolvé la vista de último ingreso del [final de septiembre de 2025](03-finales/recopilatorio/2025/final-2025-09-25.jpg) y la consulta sin subselects del [09/12/2025, práctica](03-finales/recopilatorio/2025/final-2025-12-09-practica.jpg). En **págs. 9–11** están las consignas, sus modelos y las resoluciones. Probá con usuarios y alumnos sin coincidencias |
| 20 min | Final | Hacé los puntos 3.a y 3.b de Persona en **pág. 12**. Usá la consulta del 10/12/2024 para comparar JOIN interno y LEFT JOIN |
| 10 min | Pausa |  |
| 20 min | Leer | Repasá las plantillas de trigger en **pág. 41** y el ejercicio T-SQL 4 en **págs. 48–49**. Pensá cómo validar el estado de la tabla después de UPDATE o DELETE |
| 50 min | Triggers | Escribí el 3.a del [30/07/2024](<03-finales/recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) (borrado en cascada) y el 3.b del [17/12/2024](<03-finales/recopilatorio/2024/final 17-12-24.JPG>) (restricción de laboratorios). Probá una sentencia que afecte varias filas. Corregí en **pág. 44** |
| 10 min | Margen | Completar la corrección y anotar los dos errores que más se repitieron |

### Domingo 20 — Teoría de respaldo y simulacro 1 (3 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 40 min | Leer | **págs. 80–81 (capítulo 9).** Repasá modelo estrella, hechos y dimensiones, Data Mining y ETL. Anotá una definición y un ejemplo para checksum (**pág. 77**) y snapshot (**págs. 37–39**) |
| 20 min | Desarrollo | Explicá modelo estrella, qué detecta un checksum y para qué sirve Data Mining, con un ejemplo de cada uno. Corregí con **págs. 80–81** y con los desarrollos 15 y 16 en **pág. 78** y **pág. 82** |
| 10 min | Pausa |  |
| 1 h 20 min | **Simulacro 1** | Resolver completo el [final de diciembre de 2026](03-finales/enunciados/Simulacros-2026.md#diciembre-de-2026--usuarios-e-ingresos). Tener a mano solo el enunciado durante el simulacro |
| 30 min | Corrección | Usá la **pág. 83** como índice para corregir los V/F, los desarrollos 13 y 14 y los dos prácticos. Registrá el puntaje y cuántos prácticos están completos |

### Lunes 21 — Recuperar errores y repasar árboles y grafos (1,5 h)

Si el simulacro dio **menos de 6 o ningún práctico correcto**, usá los mismos bloques de 35 y 25 min para rehacer los prácticos fallados o repetir un ejercicio del mismo patrón. Conservá los dos bloques cortos de teoría.

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 35 min | Repasar | Rehacé el práctico más flojo. Si los dos salieron, usá **págs. 64–68** para repasar completo y lleno, barridos de ABB e implementación en vector |
| 25 min | Leer | Leé **págs. 60–62**. Explicá el concepto y la clasificación, y armá una matriz y una lista de adyacencia con el mismo grafo |
| 15 min | V/F | Hacé los V/F 1 y 5 a 13, repartidos entre grafos (**pág. 62**) y árboles (**págs. 70–72**). Repasá Huffman y sus símbolos distintos en **págs. 73–74** |
| 15 min | Desarrollo | Explicá grafos y representación y corregí con el desarrollo 5 de **pág. 63**, o repetí el desarrollo que quedó más flojo en el simulacro |

### Martes 22 — Simulacro 2 y repaso final (5 h, de 9 a 16; examen a las 19)

| Horario | Qué | Detalle |
| --- | --- | --- |
| 9:00–10:20 | **Simulacro 2** | Resolver completo el [final del 28/07/2026](03-finales/enunciados/Simulacros-2026.md#28-de-julio-de-2026--carreras-y-caballos). En 3.a calcular las filas y los totales antes de elegir una opción |
| 10:20–11:00 | Corrección | Corregí con el índice del simulacro del 28/07 en **pág. 83**. Verificá ambos prácticos y reescribí los pasos fallados |
| 11:15–12:15 | Repaso breve y pausa | 45 min de repaso: escribí un desarrollo de Quick Sort o Merge Sort (20 min, **págs. 68–70**), hacé V/F de estabilidad y complejidad (10 min, **págs. 70–72**) y repasá Huffman (15 min, **págs. 73–74**). Si un práctico quedó flojo, usá parte del bloque para rehacerlo. Pausa de 15 min |
| 12:15–13:00 | Hoja de errores | Rehacer los dos errores de mayor puntaje. Revisar cardinalidad, casos sin coincidencia y disparo del trigger por sentencia |
| 13:00–14:00 | Almuerzo |  |
| 14:00–15:30 | Repaso | Empezá por el **machete de pág. 85**. De memoria, explicá hashing y árbol B/B+, ACID, dos objetos de seguridad y cuándo conviene un índice. Dibujá el interbloqueo y corregí en **pág. 34**. Terminá con los V/F fallados |
| 16:00 | Fin | Comer, descansar e ir al examen |

### Finales: cuándo y cuáles

| Final | Cuándo | Qué hacer |
| --- | --- | --- |
| 03/03/2026 y 19/05/2026 | Martes 15 y miércoles 16 | Envíos y claves positivas en **pág. 13** y **pág. 17**. Interbloqueo y saldo en **págs. 34–35** |
| 24/02/2026 | Viernes 18 | Plan de ejecución, split y fusión. Desarrollos 14 y 17 |
| Septiembre de 2025 y 09/12/2025 | Sábado 19 | Último ingreso y agregación sin subconsultas |
| 30/07/2024 y 17/12/2024 | Sábado 19 | Triggers de cascada y de validación como práctica previa |
| **Diciembre de 2026** | **Domingo 20** | **Simulacro 1 completo.** Índice de corrección en **pág. 83** |
| **28/07/2026** | **Martes 22** | **Simulacro 2 completo.** Índice de corrección en **pág. 83** |

## Cómo verificamos que vamos bien

- **Domingo 20:** objetivo de 6 o más y al menos un práctico correcto. Registrar si el error vino del SQL, del trigger o de una respuesta de teoría incompleta.
- **Lunes 21:** rehacer el punto que falló sin mirar el código. Poder explicar qué fila conserva el LEFT JOIN y qué tabla dispara el trigger.
- **Martes 22:** apuntar a que los dos prácticos del simulacro 2 estén bien. Poder explicar en menos de tres minutos árbol B/B+, seguridad, ACID, índices y deadlock.

## Material en el repo

- [Índice de corrección de simulacros](01-resumen-unificado/Resumen-final-GDD.md#10-simulacros-repaso-y-fuentes).
- [Índice de fuentes de la actualización](06-fuentes-actualizacion/README.md), con fotos originales de los finales, extractos del chat, apuntes de cursada y recopilatorios.
- [Finales 2024 resueltos](03-finales/resueltos/) para practicar variantes de SQL, triggers y concurrencia.
