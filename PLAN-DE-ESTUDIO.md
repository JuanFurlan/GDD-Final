# Plan de estudio: final de Gestión de Datos en 8 días

## Contexto

- Cursamos la materia hace 3 años y no recordamos casi nada. Necesitamos **aprobar**: 6 puntos y al menos un ejercicio práctico bien.
- Tenemos 8 días con trabajo de tiempo completo: **1,5 h por día de semana**, **3 h el sábado y el domingo** y **5 h el martes 22**, que nos pedimos en el trabajo. El examen es el **martes 22 de diciembre a las 19 h**. En total son unas **18,5 h**.
- El examen: 2 V/F con justificación (+1/−1), 2 preguntas de desarrollo (2 pts c/u) y 2 prácticos (2 pts c/u): una consulta SQL u objeto T-SQL y un multiple choice justificado.
- La base del plan es el repo [GDD-Final](https://github.com/JuanFurlan/GDD-Final). Usamos sobre todo el **resumen unificado**, `01-resumen-unificado/Resumen-final-GDD.pdf` (de acá en adelante "resumen §N" = sección N), y los finales de `03-finales/recopilatorio`.

## Qué toman: análisis de \~33 finales (2018–2024)

Revisé los finales de 2024 (10), la recopilación de 2022–2023 de `Finales GDD.docx` (\~17) y los de 2018–2019 (7). Los de 2021 están escaneados y los de 2017/2020 son enlaces, así que no entran en el conteo. Los números son aproximados.

| Tema | En cuántos finales aparece | Dónde aparece | Prioridad |
| --- | --- | --- | --- |
| **Consultas SQL**: JOIN, LEFT/RIGHT, GROUP BY, COUNT, autojoin, producto cartesiano | \~28 de 33 | Práctica (casi siempre los dos ejercicios) | **1** |
| **Transacciones, ACID, niveles de aislamiento, bloqueos, deadlock** | \~25 de 33 | Las tres partes: V/F, desarrollo y línea de tiempo A/B | **1** |
| **Integridad: constraints, triggers, vistas, funciones vs SP** | \~20 de 33 | V/F ("un CHECK siempre se reemplaza por un trigger" salió 4 veces) y práctica (codificar una restricción con trigger) | **1** |
| **Hashing vs árbol B, índices** | \~17 de 33 | Desarrollo ("compare hashing y árbol B" salió \~5 veces) y V/F | **1** |
| **OLTP vs OLAP, Data Warehouse, modelo estrella, ETL** | \~10 de 33 | Desarrollo | **2** |
| **Árboles**: barridos, ABB, completo/lleno, implementación estática, B (split y fusión) | \~9 de 33 | V/F y desarrollo | **2** |
| **Grafos**: concepto, clasificación, representación | \~8 de 33 | Desarrollo | **2** |
| **Ordenamiento y complejidad** | \~8 de 33 | V/F y desarrollo ("explique 3 algoritmos") | **2** |
| **Huffman** | \~7 de 33 | Casi siempre V/F | **3** |
| JOIN como concepto, arquitectura ANSI/DBMS, plan de ejecución | \~3–5 de 33 | Desarrollo y V/F | **3** |

**Conclusiones que ordenan el plan:**

1. **Las preguntas se repiten casi textuales.** Ejemplos: Persona con su abuelo paterno (2 veces en 2024), País/Provincia con TOP 5 y el mismo multiple choice (3 veces), CHECK vs trigger (4 veces) y hashing vs árbol B (\~5 veces). Resolver finales viejos es lo que más rinde.
2. **Con la prioridad 1 sola se puede aprobar.** Los dos prácticos (4 pts) más una pregunta de desarrollo de prioridad 1 (2 pts) suman 6. La prioridad 2 es el colchón.
3. **El práctico ya no es solo SELECT.** En 2024 aparece seguido "cree los objetos para implementar esta restricción": un trigger. Hay que saber escribir al menos un trigger simple.
4. **En los V/F, si no hay seguridad, se dejan en blanco.** Restan.

## Estrategia para aprobar

- **Objetivo de puntaje:** 2 prácticos (4) + 2 desarrollos (4) = 8 posibles, sin depender de los V/F.
- **Método:** poca lectura y mucha práctica activa. Después de cada tema: cerrar el material y escribir de memoria (V/F del banco, respuesta de 15–20 renglones o consulta). Estudiamos de a dos: uno explica y el otro corrige con el resumen.
- **Regla de los finales:** se resuelven primero sin mirar y después se corrigen. Los errores van a una hoja de "errores míos" que se repasa el último día.

## Calendario día por día

**¿Hay que leer todo el resumen? No.** Cada día dice qué secciones leer completas, cuáles solo por encima y cuáles saltear. Las referencias "§N" son secciones del resumen unificado; "V/F n" son filas del banco (§17); "Desarrollo n", las respuestas modelo (§18); "Guía SQL n" y "Guía T-SQL n", ejercicios de `04-guia-ejercicios`; y los finales están en `03-finales`.

**Regla para cada ejercicio:** primero se resuelve sin mirar, en papel. Después se compara con la solución y el error va a la hoja de errores.

### Martes 15 — SQL base (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 15 min | Leer completo | §0 (formato y estrategia) y §11 (modelo de la cátedra y cómo se une Factura con Item\_Factura) |
| 30 min | Leer completo | §12: orden de ejecución y "Reglas que deciden los multiple choice". La tabla del recetario, solo por encima |
| 30 min | Hacer | Guía SQL 1, 2 y 3 (calentamiento). Después, multiple choice 1 a 4 de §14 |
| 15 min | Final | Parte práctica del final 03/12/2024 (TOP 5 de países y el multiple choice de GROUP BY). Corregir con `03-finales/resueltos/Final-2022-07-Julio-resuelto.md`: es el mismo ejercicio |

### Miércoles 16 — Transacciones y concurrencia (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 40 min | Leer completo | §8 entero (anomalías, cuadro de niveles, bloqueos S/U/X, deadlock). De §7, solo la tabla ACID. `02-resumenes-teoria/recopilatorio/Resumen Aislamientos.pdf` (3 págs.) como repaso |
| 30 min | Hacer | Los 4 ejercicios de §15, sin mirar |
| 10 min | Final | 3.a del final de marzo 2022 (deadlock con SERIALIZABLE). Corregir con `Final-2022-03-Marzo-resuelto.md` |
| 10 min | V/F | V/F 3, 51, 52 y 53. Escribir de memoria el cuadro nivel × anomalía |

### Jueves 17 — Integridad y objetos de BD (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 35 min | Leer | §9 completo (tabla de objetos y triggers en detalle). De §7, solo "Integridad" (punto 3 de Funcionalidades) |
| 20 min | Copiar a mano | De §16, las plantillas de trigger AFTER e INSTEAD OF y la de función escalar |
| 15 min | V/F | V/F 31 a 42 |
| 20 min | Desarrollo | Escribir de memoria el Desarrollo 10 (constraints, triggers e integridad) y comparar. Leer el Desarrollo 9 (vista y seguridad) |

### Viernes 18 — Acceso a datos (1,5 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 45 min | Leer | §6: Índices, Hashing (funciones de dobles y cuadrado medio, colisiones), cuadro estático vs dinámico, Árbol B y B+, cuadro "Hashing vs árbol B". El ejemplo de inserción en árbol B, solo por encima |
| 15 min | V/F | V/F 22 a 31 |
| 30 min | Desarrollo | Escribir de memoria el Desarrollo 1 (hashing vs árbol B) en 20 renglones; leer el Desarrollo 2. Después, el 2.a y el 2.b del final 17/12/2024 (índices), con el anexo |

### Sábado 19 — SQL a fondo y triggers (3 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 20 min | Leer | §13: 13.1, 13.5, 13.6 y 13.7 (código y trampa). Saltear 13.8 a 13.13 |
| 50 min | Guía SQL | Guía SQL 8 ("en todos los depósitos"), 9 (autorreferencia de Empleado), 14 (LEFT JOIN sin NULL) y 15 (autojoin de pares) |
| 20 min | Final | 3.a y 3.b del final de abril 2024 (Persona: abuelo paterno y padres con cantidad de hijos). Corregir con el anexo |
| — | Pausa | 10 min |
| 20 min | Leer | §16: las plantillas otra vez, más 16.4 (borrar si no hay stock) y 16.5 (restricción con recursión). Saltear 16.6 a 16.8 |
| 50 min | Triggers | Guía T-SQL 10 y 12 sin mirar; después, el 3.2 del final 10/12/2024 (ciclo padre-hijo, `final 10-12-24.txt`) y el 3.b del final 17/12/2024 (una materia no puede estar en dos laboratorios el mismo día). Corregir con el anexo |

### Domingo 20 — OLAP y Data Warehouse, y simulacro 1 (3 h)

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 40 min | Leer | §10 completo. La lista "por qué OLAP duplica los datos", solo los títulos |
| 20 min | Desarrollo y V/F | Escribir de memoria el Desarrollo 8 (OLTP vs OLAP) y un párrafo sobre el modelo estrella. V/F 48 a 50 |
| — | Pausa | 10 min |
| 1 h 20 min | **Simulacro 1** | **Final 05/03/2024** completo, con reloj y sin material (CHECK vs trigger, deadlocks, OLTP vs OLAP, ACID, tabla Numeros) |
| 30 min | Corrección | Con `03-finales/resueltos`. Puntuar con el criterio real (el V/F mal resta) y anotar errores |

### Lunes 21 — Árboles y grafos, versión express (1,5 h)

Si el simulacro 1 dio **menos de 6**, este día se usa para repetir lo que falló (guía SQL 5 y 10 y §15) y árboles y grafos pasan a la mañana del martes.

| Tiempo | Qué | Detalle |
| --- | --- | --- |
| 35 min | Leer | §2 completo (sobre todo barridos con el ejemplo e implementación estática). De §3, "Árbol de búsqueda" y "Criterios de balanceo". Saltear rotaciones y bajas |
| 25 min | Leer | §1: Clasificación, Caracterización y Representación computacional. Saltear Pfaltz en detalle y Floyd |
| 15 min | V/F | V/F 1 y 5 a 13 |
| 15 min | Desarrollo | Leer los Desarrollos 4 (grafo irrestricto) y 5 (representación de grafos) |

### Martes 22 — Simulacro 2 y repaso final (5 h, de 9 a 16; examen a las 19)

| Horario | Qué | Detalle |
| --- | --- | --- |
| 9:00–10:20 | **Simulacro 2** | **Final 30/07/2024** completo, con reloj (hashing vs B+, REPEATABLE READ, objetos de integridad, OLTP vs OLAP, trigger para borrar provincias, línea de tiempo con INSERT) |
| 10:20–11:00 | Corrección | Con `FINAL 30-07-24/resolucionCatedra.txt` (respuestas de la cátedra) y el anexo |
| 11:15–12:15 | Ordenamiento y Huffman, solo V/F | §5: el cuadro comparativo y "Trampas de V/F" (saltear el detalle de cada método). §4: "Estructuras" y el V/F final. V/F 2, 4 y 14 a 21 |
| 12:15–13:00 | Hoja de errores | Rehacer cada ejercicio que se falló en la semana |
| 13:00–14:00 | Almuerzo |  |
| 14:00–15:30 | Repaso | §19 (machete) completo. Decir en voz alta los Desarrollos 1, 3, 8 y 10 y "transaccionalidad y bloqueos". Repasar los V/F que fallamos |
| 16:00 | Fin | No se estudia nada nuevo. Comer, descansar e ir al examen |

### Finales: cuándo y cuáles

| Final | Cuándo | Cómo |
| --- | --- | --- |
| 03/12/2024 (= julio 2022) | Martes 15 | Solo la parte práctica |
| Marzo 2022 | Miércoles 16 | Solo el 3.a (concurrencia) |
| 17/12/2024 | Viernes 18 y sábado 19 | El 2.a y 2.b (índices) y el 3.b (trigger) |
| Abril 2024 | Sábado 19 | Solo la práctica (Persona) |
| 10/12/2024 | Sábado 19 | Solo el 3.2 (trigger del ciclo padre-hijo) |
| **05/03/2024** | **Domingo 20** | **Simulacro 1 completo** |
| **30/07/2024** | **Martes 22** | **Simulacro 2 completo** |
| 18/10/2024 y 23/07/2024 | Opcional | Solo si sobra tiempo: leer las preguntas de desarrollo y responderlas mentalmente |

En total son **2 simulacros completos** y **5 finales parciales**, todos de 2024 salvo marzo 2022, porque son los más parecidos al examen actual.

**Total: \~18,5 h.** La prioridad 1 se estudia a fondo y la prioridad 2 en versión express, que alcanza para los V/F y para defender una pregunta de desarrollo. Lo que queda afuera a propósito: backup y tablespaces (§7), rotaciones y Pfaltz, el detalle de cada método de ordenamiento, el ejercicio completo de Huffman y los T-SQL de parcial 16.6 a 16.8. Si un día sobra tiempo: guía SQL 5 y 10, multiple choice 5 a 7 (§14) y más V/F de `VF y desarrollables reinosa`.

## Lo que no puede faltar el día del examen

- Escribir de memoria: niveles de aislamiento × anomalías, compatibilidad S/X, ACID con ejemplo.
- Responder en 20 renglones: hashing vs árbol B, OLTP vs OLAP, integridad (constraints + triggers), transaccionalidad y bloqueos, grafos (concepto, clasificación y representación).
- Resolver: autojoin, LEFT/RIGHT JOIN con COUNT, TOP N primeros y últimos, GROUP BY con HAVING, producto cartesiano con tabla vacía, y la línea de tiempo A/B que termina en deadlock.
- Escribir un trigger INSTEAD OF DELETE (borrado en cascada) y uno AFTER INSERT con ROLLBACK (restricción).

## Material de apoyo en el repo

- **Resumen unificado:** [`01-resumen-unificado/Resumen-final-GDD.pdf`](01-resumen-unificado/Resumen-final-GDD.pdf) ([Markdown](01-resumen-unificado/Resumen-final-GDD.md)). La **sección 20** es un anexo con los temas frecuentes de 2023–2024: autorreferencia de Persona, tipos de JOIN, multiple choice de cantidad de filas, triggers que se piden en la práctica, INSERT concurrente con PK duplicada, índices y performance, ETL y staging, y V/F recientes.
- **Finales resueltos** (en [`03-finales/resueltos/`](03-finales/resueltos/)):
  - [05/03/2024](03-finales/resueltos/Final-2024-03-05-resuelto.md): simulacro 1.
  - [30/07/2024](03-finales/resueltos/Final-2024-07-30-resuelto.md): simulacro 2, con las respuestas de la cátedra.
  - [Abril y 18/10/2024](03-finales/resueltos/Final-2024-04-especial-y-2024-10-18-resuelto.md): práctica de Persona.
  - [10/12/2024](03-finales/resueltos/Final-2024-12-10-resuelto.md): trigger contra ciclos padre-hijo.
  - [17/12/2024](03-finales/resueltos/Final-2024-12-17-resuelto.md): índices y laboratorios.
  - [Julio 2022](03-finales/resueltos/Final-2022-07-Julio-resuelto.md), que es el mismo que el 03/12/2024.
  - [Marzo 2022](03-finales/resueltos/Final-2022-03-Marzo-resuelto.md).
- **Enunciados:** [`03-finales/recopilatorio/2024/`](03-finales/recopilatorio/2024/).

## Cómo verificamos que vamos bien

- **Domingo 20:** el simulacro 1 tiene que dar **6 o más** sin contar los V/F. Si no llega, el lunes se dedica a lo que falló (casi seguro SQL o concurrencia) y la prioridad 2 pasa a la mañana del martes.
- **Martes 22 a la mañana:** el simulacro 2 tiene que tener los dos prácticos bien.
- **Martes 22 a la tarde:** las 5 preguntas de desarrollo de prioridad 1 se pueden decir de memoria en menos de 3 minutos cada una.
