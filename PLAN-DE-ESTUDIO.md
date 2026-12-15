# Plan de estudio: final de Gestión de Datos en 8 días

## Contexto

- **Examen:** martes 22 de diciembre de 2026 a las 19 h. Tenemos **1,5 h por día de semana**, **3 h el sábado y el domingo** y **5 h de estudio el martes 22**, dentro de la franja de 9 a 16. En total, unas **18,5 h**.
- **Aprobación:** mínimo **6 puntos y al menos un práctico correcto**. Hay dos V/F (+1 o −1 cada uno), dos desarrollos y dos prácticos (2 puntos cada uno). Seguir la hoja para saber qué justificar, cuántos renglones usar y qué dialecto pide el ejercicio. Cuando se escribe código, indicar el motor.
- **Material de trabajo:** [resumen unificado en PDF](01-resumen-unificado/Resumen-final-GDD.pdf) o [Markdown](01-resumen-unificado/Resumen-final-GDD.md). §N indica una sección del resumen. El **machete está en §19** y las soluciones de las mesas recientes en [§21](01-resumen-unificado/Resumen-final-GDD.md#21-anexo-finales-20252026).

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

**Consignas que se repetían en la muestra original:** Persona y su abuelo paterno (2 veces en 2024), TOP 5 de países con el mismo multiple choice (3 veces), CHECK vs. trigger (4 veces) y comparación de hashing con árbol B (~5 veces). **Usuarios/Ingresos** aparece en marzo de 2018, septiembre de 2025 y diciembre de 2026. **Carreras/Caballos** con puestos consecutivos aparece en septiembre de 2019 y febrero de 2026, y en julio de 2026 volvió con una regla distinta por carrera. [Fuentes y corrección de las variantes](01-resumen-unificado/Resumen-final-GDD.md#216-corrección-de-prácticos-de-repaso)

## Estrategia para aprobar

- **Puntaje:** dos desarrollos y un práctico correctos suman 6. Dos prácticos y un desarrollo también. Apuntamos a resolver los cuatro puntos de 2 y usamos los V/F cuando tenemos seguridad.
- **Práctica:** resolver en papel durante el tiempo indicado, anotar el motor y justificar donde se pida. Para los simulacros, usar los [enunciados preparados para practicar](03-finales/enunciados/Simulacros-2026.md) y consultar §21 recién al corregir.
- **Corrección:** anotar cada error con su causa: consigna, cardinalidad, sintaxis, bloqueo o definición. Rehacer el punto sin leer la solución. Desconfiar de un SQL que funciona con una fila y falla al repetir usuarios, hijos o coincidencias.

## Calendario día por día

### Martes 15 — SQL base (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 15 min | Leer | §0 y SQL en pocas líneas del §19. Fijar qué representa cada fila del resultado y cuándo el enunciado restringe las subconsultas |
| 30 min | Leer y resolver | §12: LEFT JOIN, filtro en ON vs. WHERE y COUNT. Elegir una opción en los MC 2 y 4 de §14 y corregir con el solucionario al final de esa sección |
| 30 min | Final | Resolver el 3.a del [03/03/2026](03-finales/recopilatorio/2026/final-2026-03-03.jpg). Probar con 2 materiales y 3 productos y corregir con el apartado «Resolución del 03/03/2026» de §21.3 y con el MC 3 de §14 |
| 15 min | Final | Resolver el 3.b del [19/05/2026](03-finales/recopilatorio/2026/final-2026-05-19.jpg). Corregir con «Resolución del 19/05/2026» en §21.4 y probar qué pasa con menos de diez claves positivas |

### Miércoles 16 — Transacciones y concurrencia (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 40 min | Leer | §8: anomalías, aislamiento, bloqueos S/U/X y deadlock. De §7, la tabla ACID y el ejemplo del Desarrollo 3 |
| 30 min | Hacer | §15, ejercicios 1 a 4. Marcar cuándo cada sesión toma y libera S, y cuándo necesita X. Revisar «Resoluciones de concurrencia» al terminar |
| 10 min | Final | Resolver el 3.b del [03/03/2026](03-finales/recopilatorio/2026/final-2026-03-03.jpg) y comparar REPEATABLE READ con el caso SERIALIZABLE de §15. Corregir con §21.3 |
| 10 min | V/F | V/F 51 a 53. Dibujar de memoria el cuadro de aislamiento y decidir si una lectura antes del COMMIT es sucia (§21.4) |

### Jueves 17 — Integridad y objetos de BD (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 35 min | Leer | §9: vista, stored procedure, CHECK y trigger. De §7, integridad y permisos. Preparar un ejemplo de seguridad para cada objeto |
| 20 min | Escribir | De §16, escribir de memoria las plantillas AFTER e INSTEAD OF. Indicar qué contienen inserted y deleted ante INSERT, UPDATE y DELETE |
| 15 min | V/F | Del §17, elegir los de CHECK, funciones, procedimientos y triggers. Justificar con un ejemplo de regla de una fila y otro de varias filas |
| 20 min | Desarrollo | Escribir el Desarrollo 13 (dos objetos de seguridad) y el 10 (constraints, triggers e integridad). Comparar con §18 |

### Viernes 18 — Acceso a datos (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 45 min | Leer y dibujar | §6: árbol B/B+, búsqueda por igualdad y rango, split y fusión. Dibujar un split y una fusión usando el [apunte de acceso a datos](06-fuentes-actualizacion/cursada/acceso-a-datos-1c-2024.pdf) |
| 15 min | V/F | V/F 22 a 31 de §17. Explicar en una línea qué es una colisión y por qué B+ permite recorrer un rango |
| 30 min | Desarrollo | Escribir los Desarrollos 1, 14 y 17 en versión breve. Usar el 2.a y el 2.b del [24/02/2026](03-finales/recopilatorio/2026/final-2026-02-24.jpg) para practicar plan de ejecución, split y fusión |

### Sábado 19 — SQL a fondo y triggers (3 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 20 min | Leer | §13.6 y §14 MC 2 a 4. Identificar una fila por entidad, filtro de coincidencia y agregado |
| 50 min | Hacer | Resolver la vista de último ingreso del [final de septiembre de 2025](03-finales/recopilatorio/2025/final-2025-09-25.jpg) y la consulta sin subselects del [09/12/2025, práctica](03-finales/recopilatorio/2025/final-2025-12-09-practica.jpg). Probar con usuarios o alumnos sin coincidencias y corregir con §21.6 |
| 20 min | Final | Hacer las consignas 3.a y 3.b de §20.1 (Persona) antes de mirar la resolución. Usar la consulta del 10/12/2024 para comparar un JOIN interno con un LEFT JOIN |
| 10 min | Pausa |  |
| 20 min | Leer | §16: plantillas de trigger y ejercicio 16.4. Repasar cómo validar sobre el estado de la tabla después de un UPDATE o DELETE |
| 50 min | Triggers | Escribir el 3.a del [30/07/2024](<03-finales/recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) (borrado en cascada) y el 3.b del [17/12/2024](<03-finales/recopilatorio/2024/final 17-12-24.JPG>) (restricción de laboratorios). Probar una sentencia que afecte varias filas y corregir con §20.4 |
| 10 min | Margen | Completar la corrección y anotar los dos errores que más se repitieron |

### Domingo 20 — Teoría de respaldo y simulacro 1 (3 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 40 min | Leer | §10: modelo estrella, tabla de hechos, dimensiones y Data Mining. §20.7: ETL y staging. §7 y §9: una definición y un ejemplo de checksum y snapshot |
| 20 min | Desarrollo | Escribir en pocas líneas modelo estrella, checksum y Data Mining con ejemplo. Comparar con §10 y Desarrollos 15 y 16 |
| 10 min | Pausa |  |
| 1 h 20 min | **Simulacro 1** | Resolver completo el [final de diciembre de 2026](03-finales/enunciados/Simulacros-2026.md#diciembre-de-2026--usuarios-e-ingresos). Tener a mano solo el enunciado durante el simulacro |
| 30 min | Corrección | Corregir con §21.1 y los Desarrollos 13 y 14. Registrar el puntaje y cuántos prácticos están completos |

### Lunes 21 — Recuperar errores y repasar árboles y grafos (1,5 h)

Si el simulacro dio **menos de 6 o ningún práctico correcto**, usá los mismos bloques de 35 y 25 min para rehacer los prácticos fallados o repetir un ejercicio del mismo patrón. Conservá los dos bloques cortos de teoría.

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 35 min | Repasar | Rehacer el práctico más flojo. Si los dos salieron, §2 y §3: completo vs. lleno según la cátedra, barridos de ABB e implementación en vector |
| 25 min | Leer | §1: concepto, clasificación y representación de grafos. Hacer un ejemplo de matriz y lista de adyacencia |
| 15 min | V/F | V/F 1 y 5 a 13 de §17. Repasar símbolos distintos y cantidad de nodos en Huffman (§4) |
| 15 min | Desarrollo | Explicar grafos y representación (Desarrollo 5), o repetir el desarrollo que quedó más flojo en el simulacro |

### Martes 22 — Simulacro 2 y repaso final (5 h, de 9 a 16; examen a las 19)

| Horario | Qué | Detalle |
| --- | --- | --- |
| 9:00–10:20 | **Simulacro 2** | Resolver completo el [final del 28/07/2026](03-finales/enunciados/Simulacros-2026.md#28-de-julio-de-2026--carreras-y-caballos). En 3.a calcular las filas y los totales antes de elegir una opción |
| 10:20–11:00 | Corrección | §21.2 y Desarrollos 1 y 13. Verificar ambos prácticos y escribir de nuevo los pasos que faltaron |
| 11:15–12:15 | Repaso breve y pausa | 45 min de repaso: escribir un desarrollo de Quick Sort o Merge Sort (20 min), hacer V/F de estabilidad y complejidad (10 min) y repasar Huffman (15 min). Si quedó flojo un práctico, dedicar parte del bloque a rehacerlo. Pausa de 15 min |
| 12:15–13:00 | Hoja de errores | Rehacer los dos errores de mayor puntaje. Revisar cardinalidad, casos sin coincidencia y disparo del trigger por sentencia |
| 13:00–14:00 | Almuerzo |  |
| 14:00–15:30 | Repaso | §19 completo. Decir en voz alta los Desarrollos 1, 3, 13, 14 y 17 y dibujar el deadlock de §21.3. Repasar los V/F fallados |
| 16:00 | Fin | Comer, descansar e ir al examen |

### Finales: cuándo y cuáles

| Final | Cuándo | Qué hacer |
| --- | --- | --- |
| 03/03/2026 y 19/05/2026 | Martes 15 y miércoles 16 | Multiplicación de filas, TOP de ambos extremos y deadlock. §21.3 y §21.4 |
| 24/02/2026 | Viernes 18 | Plan de ejecución, split y fusión. Desarrollos 14 y 17 |
| Septiembre de 2025 y 09/12/2025 | Sábado 19 | Último ingreso y agregación sin subconsultas |
| 30/07/2024 y 17/12/2024 | Sábado 19 | Triggers de cascada y de validación como práctica previa |
| **Diciembre de 2026** | **Domingo 20** | **Simulacro 1 completo.** Corrección en §21.1 |
| **28/07/2026** | **Martes 22** | **Simulacro 2 completo.** Corrección en §21.2 |

## Cómo verificamos que vamos bien

- **Domingo 20:** objetivo de 6 o más y al menos un práctico correcto. Registrar si el error vino del SQL, del trigger o de una respuesta de teoría incompleta.
- **Lunes 21:** rehacer el punto que falló sin mirar el código. Poder explicar qué fila conserva el LEFT JOIN y qué tabla dispara el trigger.
- **Martes 22:** apuntar a que los dos prácticos del simulacro 2 estén bien. Poder explicar en menos de tres minutos árbol B/B+, seguridad, ACID, índices y deadlock.

## Material en el repo

- [Resumen actualizado y simulacros resueltos en §21](01-resumen-unificado/Resumen-final-GDD.md#21-anexo-finales-20252026).
- [Índice de fuentes de la actualización](06-fuentes-actualizacion/README.md), con fotos originales de los finales, extractos del chat, apuntes de cursada y recopilatorios.
- [Finales 2024 resueltos](03-finales/resueltos/) para practicar variantes de SQL, triggers y concurrencia.
