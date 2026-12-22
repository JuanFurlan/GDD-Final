# Resumen final — Gestión de Datos

Material de estudio para el final de Gestión de Datos (UTN-FRBA) · Diciembre 2026

## Índice

| Tema | Qué incluye | Pág. |
| --- | --- | ---: |
| [0. Cómo es el final y cómo encararlo](#0-cómo-es-el-final-y-cómo-encararlo) | Puntaje, formato y estrategia | 2 |
| [1. SQL y consultas](#1-sql-y-consultas) | JOIN, agregación, equivalencias ANSI/T-SQL, consultas de finales y guía | 3 |
| [2. Transacciones y concurrencia](#2-transacciones-y-concurrencia) | ACID, anomalías, niveles de aislamiento, bloqueos e interbloqueos | 26 |
| [3. Objetos, integridad y seguridad](#3-objetos-integridad-y-seguridad) | Permisos, vistas, constraints, procedimientos, triggers y T-SQL | 33 |
| [4. Índices, hashing y árboles B](#4-índices-hashing-y-árboles-b) | Árbol B/B+, colisiones, split, fusión y plan de ejecución | 49 |
| [5. Grafos](#5-grafos) | Clasificación, representación, recorridos y caminos | 55 |
| [6. Árboles, complejidad y ordenamiento](#6-árboles-complejidad-y-ordenamiento) | ABB, AVL, barridos, complejidad y métodos de ordenamiento | 59 |
| [7. Compresión y Huffman](#7-compresión-y-huffman) | Tabla de frecuencias, árbol de Huffman y codificación | 67 |
| [8. Modelo relacional y DBMS](#8-modelo-relacional-y-dbms) | ANSI/SPARC, backup, recuperación y checksum | 70 |
| [9. Business Intelligence, OLAP y Data Warehouse](#9-business-intelligence-olap-y-data-warehouse) | OLTP, modelo estrella, ETL, staging y Data Mining | 73 |
| [10. Simulacros, repaso y fuentes](#10-simulacros-repaso-y-fuentes) | Enunciados y guía de corrección de las dos mesas de 2026 | 77 |
| [Machete de una página](#machete-de-una-página) | Tablas y reglas para el repaso final | 78 |

## 0. Cómo es el final y cómo encararlo

| Parte | Qué piden | Puntaje |
| --- | --- | --- |
| 1.a y 1.b | Verdadero o Falso. Justificar si lo pide el enunciado | +1 si está bien, **−1 si está mal** |
| 2.a y 2.b | Teoría a desarrollar. En las mesas revisadas hubo límites de 15, 20 y 30 renglones | 2 puntos cada una |
| 3.a y 3.b | SQL, objetos de base de datos, resultado de una consulta o concurrencia. Pueden pedir **dos ejercicios de código** | 2 puntos cada uno |

Para aprobar hacen falta **6 puntos y al menos un ejercicio práctico correcto**. En todo ejercicio con código hay que **aclarar el motor** (por ejemplo, "Motor: SQL Server").

**Estrategia**

- **Puntaje objetivo:** dos desarrollos y un práctico correctos suman 6. Dos prácticos y un desarrollo también. Usá los V/F para sumar cuando puedas defender la respuesta.
- **V/F:** si dudás, conviene dejarlo en blanco. Con palabras como "siempre" o "nunca", buscá un contraejemplo. Cuando te pidan justificar, escribí la regla y el caso que decide la respuesta.
- **Teoría:** seguí el límite de renglones de la hoja. Arrancá con la definición, respondé cada punto pedido y cerrá con un ejemplo breve.
- **Consulta SQL:** fijá qué representa cada fila del resultado y qué pasa cuando falta una relación o hay varias coincidencias. Para practicar según el criterio de la cátedra, evitá subconsultas en el FROM. Si el punto dice **sin subconsultas**, evitá también las del SELECT, WHERE y HAVING. Si pide **ANSI SQL**, revisá las funciones y la sintaxis del motor.
- **Multiple choice:** calculá primero las filas, las columnas y el valor de cada agregado. Si el enunciado admite "ninguna de las anteriores", escribí el resultado que realmente arroja la consulta.

## 1. SQL y consultas

### Orden lógico de ejecución

1. **FROM y JOIN:** arma las filas combinadas.
2. **WHERE:** filtra **filas** (no puede usar funciones de agregación ni alias del SELECT).
3. **GROUP BY:** agrupa.
4. **HAVING:** filtra **grupos** (acá van SUM, COUNT, AVG…).
5. **SELECT:** calcula columnas y alias.
6. **DISTINCT**.
7. **ORDER BY:** puede usar alias, número de columna o agregados.
8. **TOP:** se queda con las primeras N filas del orden.

### Reglas que deciden los multiple choice

- Con GROUP BY, **toda columna del SELECT que no esté agregada debe estar en el GROUP BY**.
- **Las funciones de agregación ignoran los NULL** (salvo COUNT(\*)). COUNT(columna) cuenta los no nulos; COUNT(DISTINCT columna), los distintos no nulos. AVG divide solo por los no nulos. SUM o MAX de un conjunto vacío devuelven **NULL**; COUNT devuelve **0**.
- **INNER JOIN** deja solo las filas con pareja. **LEFT JOIN** conserva todas las de la izquierda y completa con NULL. Un filtro como `WHERE derecha.fecha >= ...` descarta las filas sin pareja. Si querés preservar esas filas y filtrar solo las coincidencias, poné esa condición en el ON.
- **Un JOIN 1 a N multiplica filas:** si cada factura tiene 4 ítems, SUM(fact\_total) suma cada total 4 veces. Con **dos relaciones 1 a N independientes** desde la misma fila, se multiplican sus cardinalidades (3 materiales × 4 productos = 12 filas). Para contar entidades distintas, usá su clave con COUNT(DISTINCT) cuando corresponda. Para sumar, calculá al nivel correcto ([Envíos](#envíos-multiplicación-de-filas-03032026)).
- `NULL = NULL` da desconocido. Para buscar nulos, usá `IS NULL`. Si la subconsulta de `NOT IN` devuelve un NULL, las filas sin coincidencia dan desconocido y se descartan. Para expresar que no hay pareja, usá `NOT EXISTS`.
- GROUP BY agrupa **todos los NULL en un mismo grupo**.
- **TOP sin ORDER BY** devuelve N filas cualesquiera. `TOP 1 ... ORDER BY x DESC` con empate devuelve una sola fila arbitraria: agregá un desempate (`, codigo ASC`) o usar `TOP 1 WITH TIES`.
- **UNION** elimina duplicados. **UNION ALL** conserva todas las filas. Ambas exigen igual cantidad de columnas y tipos compatibles. El ORDER BY del resultado combinado va al final y usa los nombres de la primera consulta.
- Una subconsulta escalar (en el SELECT o comparada con `=`, `>`) devuelve **un valor**. Con cero filas, el valor es NULL. Con más de una fila, se produce un error.
- División entera: `5 / 2 = 2` en SQL Server si ambos son enteros. Para porcentajes, multiplicá por `1.0` o usá CAST a DECIMAL.

### Equivalencias entre ANSI SQL y SQL Server

**ANSI SQL** es el estándar. **T-SQL** es el dialecto de SQL Server: comparte el núcleo que ya usaste y tiene sus propias extensiones. `SELECT`, `LEFT JOIN`, `GROUP BY`, `CASE`, `COUNT`, `EXISTS` y `CAST` se pueden usar en una consulta ANSI. La columna de SQL Server está pensada para la versión 2019 del TP. [Funciones de fecha de SQL Server 2019](https://learn.microsoft.com/en-us/sql/t-sql/functions/date-and-time-data-types-and-functions-transact-sql?view=sql-server-ver15)

| Qué querés hacer | ANSI SQL | SQL Server (T-SQL) |
| --- | --- | --- |
| Usar un valor si falta un dato | `COALESCE(nombre, 'Sin Cliente')` | `ISNULL(nombre, 'Sin Cliente')` o `COALESCE(nombre, 'Sin Cliente')` |
| Obtener la fecha de hoy | `CURRENT_DATE` | `CAST(GETDATE() AS date)` |
| Obtener fecha y hora | `CURRENT_TIMESTAMP` | `GETDATE()` o `CURRENT_TIMESTAMP` |
| Escribir una fecha fija | `DATE '2026-12-15'` | `CAST('2026-12-15' AS date)` |
| Extraer año o mes | `EXTRACT(YEAR FROM fecha)` o `EXTRACT(MONTH FROM fecha)` | `YEAR(fecha)` o `MONTH(fecha)` |
| Sumar o restar días | `fecha + INTERVAL '7' DAY` o `fecha - INTERVAL '7' DAY` | `DATEADD(DAY, 7, fecha)` o `DATEADD(DAY, -7, fecha)` |
| Obtener las 5 primeras filas | `SELECT clave FROM Numeros ORDER BY clave FETCH FIRST 5 ROWS ONLY` | `SELECT TOP (5) clave FROM Numeros ORDER BY clave` |
| Convertir un dato | `CAST(x AS DECIMAL(10,2))` | `CAST(x AS DECIMAL(10,2))` o `CONVERT(DECIMAL(10,2), x)` |
| Tomar 3 caracteres desde el primero | `SUBSTRING(codigo FROM 1 FOR 3)` | `SUBSTRING(codigo, 1, 3)` |
| Unir dos textos, tomando NULL como vacío | `COALESCE(a, '') \|\| COALESCE(b, '')` | `CONCAT(a, b)` |
| Numerar filas de un resultado | `ROW_NUMBER() OVER (ORDER BY nombre, id)` | `ROW_NUMBER() OVER (ORDER BY nombre, id)` |

- **Fechas.** Para reemplazar un filtro con `DATEDIFF(DAY, fecha, GETDATE())`, compará contra una fecha de corte como en el ejemplo de abajo. `DATEDIFF(DAY, ...)` cuenta cruces de medianoche. Si comparás un timestamp directamente, podés cambiar qué filas pasan cerca del límite. [DATEDIFF en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/functions/datediff-transact-sql) · [Fecha e intervalos en SQL](https://www.postgresql.org/docs/18/functions-datetime.html)
- **Valores NULL.** Usá argumentos de tipos compatibles al pasar de `ISNULL` a `COALESCE`. En SQL Server difieren en cómo determinan el tipo de retorno. [COALESCE e ISNULL en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/coalesce-transact-sql)
- **Restricciones del final.** El [15/12/2026](#países-numeración-alfabética-sin-row_number-15122026) prohibió `ROW_NUMBER()` explícitamente. Contá cuántas filas vienen antes y sumá 1. El [24/02/2026](../03-finales/recopilatorio/2026/final-2026-02-24.jpg) prohibió `LEFT JOIN` en su 3.a. Aplicá esas restricciones al punto que las pide. [Sintaxis estándar de FETCH](https://www.postgresql.org/docs/18/sql-select.html#SQL-LIMIT) · [Funciones de ventana del estándar](https://wiki.postgresql.org/wiki/SQL2008_windowing_queries) · [Operaciones con texto](https://www.postgresql.org/docs/18/functions-string.html)

#### Ejemplo de conversión a ANSI SQL (24/02/2026)

**3.a. Consigna.** Reescribí la consulta de facturas en ANSI SQL, sin `LEFT JOIN`. Debe conservar las facturas de hace más de 365 días, mostrar su número e importe y usar «Sin Cliente» cuando falta el nombre. La consulta original usaba `ISNULL`, `DATEDIFF` y `GETDATE()`. [Foto del final](../03-finales/recopilatorio/2026/final-2026-02-24.jpg)

**Resolución.** Si `Clientes.codcli` identifica un solo cliente, una subconsulta correlacionada puede traer su nombre. Si no encuentra una fila, `COALESCE` usa el texto alternativo.

```sql
SELECT f.nrofactura, f.importe,
       COALESCE((SELECT c.nombre
                 FROM Clientes c
                 WHERE c.codcli = f.codcli), 'Sin Cliente') AS cliente
FROM Facturas f
WHERE CAST(f.fecha AS DATE) < CURRENT_DATE - INTERVAL '365' DAY;
```

El `FROM Facturas` conserva las facturas sin cliente. Al convertir la columna a `DATE` y comparar con `<`, quedan las de **más de** 365 días y se excluyen las de exactamente 365 días.

### Recetario de patrones (con su ejercicio de la guía)

| Pide | Patrón |
| --- | --- |
| "El cliente o el producto que **más** …" (una columna por fila) | Subconsulta correlacionada con `TOP 1 … GROUP BY … ORDER BY SUM(…) DESC, codigo ASC` en el SELECT (guía 10, 16, 18) |
| "El **segundo** más vendido" | `TOP 1 … WHERE x NOT IN (SELECT TOP 1 …)` con el mismo orden (guía 18) |
| "Los **N primeros y los N últimos**" | `WHERE id IN (SELECT TOP N … ORDER BY … DESC) OR id IN (SELECT TOP N … ORDER BY … ASC)` (guía 10, final de julio 2022) |
| "Que tengan … en **todos** los depósitos o rubros" | `HAVING COUNT(DISTINCT deposito) = (SELECT COUNT(*) FROM DEPOSITO)` (guía 8) |
| "Más que el año anterior" | `HAVING SUM(…) > ISNULL((subconsulta correlacionada del año − 1), 0)` (guía 5) |
| "**Todos** los clientes, sin NULL" | `LEFT JOIN` con el filtro en el ON e `ISNULL(…, 0)`; o UNION con `NOT EXISTS` (guía 14) |
| "**Pares** de productos vendidos juntos" | Autojoin de Item\_Factura sobre la misma factura con `i1.item_producto > i2.item_producto` para no repetir pares (guía 15) |
| "**Periodo** YYYYMM" | `CONVERT(char(6), fact_fecha, 112)` o `FORMAT(fact_fecha, 'yyyyMM')` o `RIGHT('0' + CAST(MONTH(f) AS varchar), 2)` (guía 17) |
| "**Trimestre**" | `DATEPART(QUARTER, fact_fecha)` o `(MONTH(fact_fecha) - 1) / 3 + 1` |
| "Mostrar la **leyenda** X si…" | `CASE WHEN condición THEN 'X' ELSE 'Y' END` |
| "Productos **compuestos** o no" | `IN` o `NOT IN (SELECT comp_producto FROM Composicion)`; contar compuestos con `COUNT(DISTINCT CASE WHEN … THEN prod_codigo END)` |
| "Porcentaje del total" | `SUM(x) * 100.0 / (SELECT SUM(x) FROM … mismo período)` |
| "Sin subselects en el FROM" | JOIN, agregación en la consulta principal o subconsulta en SELECT, WHERE o HAVING. Si la consigna prohíbe todas las subconsultas, usá JOIN y agregación |

**Filtrar artículos o filtrar grupos:** si la consigna dice "solo tener en cuenta los **artículos** que…", el filtro va en el **WHERE** (antes de agrupar). Si dice "solo mostrar los **rubros** que…", va en el **HAVING** (guía 6).

- Para hacer **UNION**, las consultas deben tener la misma cantidad de columnas, en el mismo orden y con tipos compatibles.
- **COUNT(columna) no cuenta los NULL**; COUNT(\*) cuenta filas.

### Tipos de JOIN

**Consigna.** Definí el concepto de JOIN, enumerá los tipos que viste en la materia y explicá cada uno con un ejemplo.

**Resolución.** Un JOIN combina filas de dos orígenes. Explicá qué filas se conservan según la condición de unión. [Respuesta con ejemplos](../03-finales/resueltos/Final-2024-04-especial-y-2024-10-18-resuelto.md)

| Tipo | Devuelve |
| --- | --- |
| INNER | Solo las filas con pareja en ambas tablas |
| LEFT | Todas las de la izquierda; NULL donde no hay pareja |
| RIGHT | Todas las de la derecha; NULL donde no hay pareja |
| FULL | Todas las de ambas tablas |
| CROSS (o `FROM t1, t2` sin condición) | Producto cartesiano: n × m filas. **Si una tabla está vacía, el resultado es vacío** (finales de 2019) |
| SELF | Una tabla unida consigo misma ([práctica con Persona](#persona-y-su-padre-abril-y-octubre-de-2024)) |

Para practicar, empezá por los MC 2 y 4, y seguí con Envíos, Último acceso y las cinco claves positivas de cada extremo. Los ejercicios de los finales tienen el modelo junto a la consigna. Los de guía y parcial usan el modelo de facturación.

### Multiple choice de SQL

**Cómo practicar:** elegí una opción por ejercicio y justificá qué filas sobreviven al JOIN y al WHERE, qué representa cada grupo y cómo afectan los NULL. Las respuestas están después del MC 7. El MC 1 está adaptado de un final. Las opciones de los MC 2 a 7 son de práctica.

**Motor: SQL Server.** Todos usan el modelo de País, Provincia y Ciudad del final de julio de 2022.

![País se relaciona con Provincia por IDPAIS y Provincia con Ciudad por IDPCIA](diagramas/paises-provincias-ciudades.svg)

El país 1 tiene las provincias 1 (100 habitantes, 3 ciudades) y 2 (50 habitantes, sin ciudades). El país 2 tiene la provincia 3 (10 habitantes, 1 ciudad). El país 3 tiene la provincia 4 (HABITANTES NULL). El país 4 no tiene provincias.

#### MC 1: agrupar por país (final julio 2022)

¿Qué filas y columnas devuelve esta consulta?

```sql
SELECT pa.IDPAIS, SUM(pro.HABITANTES), COUNT(*)
FROM Pais pa, Provincia pro
WHERE pa.IDPAIS = pro.IDPAIS
GROUP BY pa.IDPAIS
```

| Opción | Filas | Col. 2 | Col. 3 |
| --- | --- | --- | --- |
| A | 1 por país con al menos 1 ciudad | Habitantes del país | Ciudades del país |
| B | 1 por país | Habitantes del país | Provincias del país |
| C | 1 por país con al menos 1 provincia | Habitantes de la provincia | Provincias del país |
| D | 1 por país con al menos 1 provincia | Habitantes del país | Provincias del país |

#### MC 2: LEFT JOIN y COUNT(\*)

¿Qué devuelve la consulta para el **país 4**? Las tuplas muestran las columnas en el orden del SELECT.

```sql
SELECT pa.IDPAIS, COUNT(*), COUNT(pro.IDPCIA), SUM(pro.HABITANTES)
FROM Pais pa LEFT JOIN Provincia pro ON pro.IDPAIS = pa.IDPAIS
GROUP BY pa.IDPAIS
```

- **A.** `(4, 0, 0, NULL)`.
- **B.** `(4, 1, 0, NULL)`.
- **C.** `(4, 1, 1, 0)`.
- **D.** El país 4 queda fuera del resultado.

#### MC 3: un JOIN de más multiplica la suma

¿Qué filas devuelve? El orden de las filas es indistinto.

```sql
SELECT pa.IDPAIS, SUM(pro.HABITANTES), COUNT(*)
FROM Pais pa
JOIN Provincia pro ON pro.IDPAIS = pa.IDPAIS
JOIN Ciudad c ON c.IDPCIA = pro.IDPCIA
GROUP BY pa.IDPAIS
```

- **A.** `(1, 150, 3)` y `(2, 10, 1)`.
- **B.** `(1, 100, 1)` y `(2, 10, 1)`.
- **C.** `(1, 300, 3)` y `(2, 10, 1)`.
- **D.** `(1, 300, 3)`, `(2, 10, 1)`, `(3, NULL, 0)` y `(4, NULL, 0)`.

#### MC 4: filtro sobre la tabla derecha de un LEFT JOIN

¿Qué países aparecen y qué valor tiene el COUNT en cada fila?

```sql
SELECT pa.IDPAIS, COUNT(pro.IDPCIA)
FROM Pais pa LEFT JOIN Provincia pro ON pro.IDPAIS = pa.IDPAIS
WHERE pro.HABITANTES > 20
GROUP BY pa.IDPAIS
```

- **A.** Los cuatro países. El país 1 tiene 2 y los demás tienen 0.
- **B.** Solo los países 1 y 2. El país 1 tiene 2 y el 2 tiene 1.
- **C.** Solo el país 1, con 1.
- **D.** Solo el país 1, con 2.

#### MC 5: NOT IN con NULL

¿Qué valor devuelve el COUNT?

```sql
SELECT COUNT(*) FROM Pais
WHERE IDPAIS NOT IN (SELECT HABITANTES FROM Provincia)
```

- **A.** 0.
- **B.** 3.
- **C.** 4.
- **D.** NULL.

#### MC 6: agregados y NULL

Si `HABITANTES` es de tipo `int` en SQL Server, ¿qué devuelve la consulta?

```sql
SELECT AVG(HABITANTES), COUNT(HABITANTES), COUNT(*) FROM Provincia
```

- **A.** `(40, 4, 4)`.
- **B.** `(53, 3, 4)`.
- **C.** `(53, 4, 4)`.
- **D.** `(NULL, 3, 4)`.

#### MC 7: WHERE o HAVING

Se quiere mostrar el ID y la población total de los países cuya **suma de habitantes supera 120**. Todas las opciones empiezan con `SELECT IDPAIS, SUM(HABITANTES) FROM Provincia`. ¿Cómo debe continuar la consulta?

- **A.** `WHERE HABITANTES > 120 GROUP BY IDPAIS`.
- **B.** `WHERE SUM(HABITANTES) > 120 GROUP BY IDPAIS`.
- **C.** `GROUP BY IDPAIS HAVING MAX(HABITANTES) > 120`.
- **D.** `GROUP BY IDPAIS HAVING SUM(HABITANTES) > 120`.

#### Respuestas y justificaciones

1. **D.** La igualdad de IDs en el WHERE une solo países con provincias. Queda una fila por provincia antes de agrupar. Después, SUM suma habitantes conocidos y COUNT(\*) cuenta provincias. Resultado: `(1, 150, 2)`, `(2, 10, 1)` y `(3, NULL, 1)`. Se usa `Provincia`, el nombre del modelo, para resolver la consulta.
2. **B.** El LEFT JOIN conserva al país 4 con una fila cuyos campos de Provincia son NULL. COUNT(\*) cuenta esa fila, COUNT(IDPCIA) ignora el NULL y SUM devuelve NULL. En el país 3 hay una provincia real con habitantes desconocidos, así que el resultado para ese país es `(3, 1, 1, NULL)`.
3. **C.** Hay una fila por ciudad antes de agrupar. La provincia 1 aporta sus 100 habitantes tres veces, la provincia 2 queda fuera porque carece de ciudades y la provincia 3 aporta 10 una vez. COUNT(\*) cuenta ciudades.
4. **D.** El WHERE conserva las dos provincias del país 1 (100 y 50 habitantes). La del país 2 tiene 10, y para los países 3 y 4 la comparación con NULL da desconocido. Si movés el filtro al ON, aparecen todos los países y el COUNT da 0 para el 2, el 3 y el 4.
5. **A.** Los IDs no coinciden con 100, 50 ni 10, pero compararlos con el NULL de la subconsulta deja el NOT IN en desconocido. Ninguna fila pasa el WHERE. Para expresar que falta una coincidencia, usá NOT EXISTS o filtrá los NULL de la subconsulta.
6. **B.** AVG promedia 100, 50 y 10. En SQL Server, al recibir un `int` devuelve el promedio entero, 53. COUNT(HABITANTES) cuenta 3 valores y COUNT(\*) cuenta 4 filas. Para tener decimales podés usar `AVG(HABITANTES * 1.0)`. [AVG en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/functions/avg-transact-sql#return-types)
7. **D.** Primero se agrupa por país y luego HAVING aplica el filtro sobre la suma. Así queda el país 1 con 150. La opción A filtra provincias individuales, B intenta usar un agregado en WHERE y C compara la mayor provincia en vez del total.

### Práctica de SQL con finales

#### Usuarios e Ingresos: último acceso (diciembre de 2026)

![Usuarios e Ingresos relacionados por idUsuario](diagramas/usuarios-ingresos.svg)

El primer acceso se registra como fecha de alta. En Ingresos se registran los siguientes. En marzo de 2018 y septiembre de 2025 se tomó una variante con el mismo modelo ([vista de último ingreso](#vista-de-último-ingreso-septiembre-de-2025-y-marzo-de-2018)).

**3.a. Consigna.** Mostrá el ID y la fecha del último ingreso de cada usuario. Si nunca volvió a ingresar, usá la fecha de alta. No podés usar funciones de usuario ni subconsultas en el FROM.

**Resolución.**

```sql
-- Motor: SQL Server
SELECT u.idUsuario, COALESCE(MAX(i.Fecha), u.FechaAlta) AS UltimoIngreso
FROM dbo.Usuarios AS u
LEFT JOIN dbo.Ingresos AS i ON i.idUsuario = u.idUsuario
GROUP BY u.idUsuario, u.FechaAlta;
```

**Trampa:** el LEFT JOIN conserva al usuario sin accesos posteriores. MAX agrupa sus coincidencias en una fila y COALESCE usa FechaAlta cuando MAX devuelve NULL. Agrupá por el ID para que dos usuarios con el mismo nombre queden separados.

[Enunciado compartido en Telegram](../03-finales/recopilatorio/2026/final-2026-12-compartido-03.jpg)

#### Vista de último ingreso (septiembre de 2025 y marzo de 2018)

![Usuarios e Ingresos relacionados por idUsuario](diagramas/usuarios-ingresos.svg)

`Ingresos` registra un acceso por usuario por día. Se pide una vista con nombre, apellido y última fecha de ingreso por usuario, usando la fecha de alta si nunca ingresó. [Enunciado de septiembre de 2025](../03-finales/recopilatorio/2025/final-2025-09-25.jpg) · [Material de marzo de 2018](../03-finales/recopilatorio/2018/2018-Final_12_de_Marzo.pdf)

**3.a. Consigna.** Elegí qué sucede con la vista propuesta. Si elegís II, III o IV, justificá y reescribí la vista.

```sql
CREATE VIEW vw_final (nombre, apellido, ultimoIngreso) AS
SELECT u.nombre, u.apellido, MAX(i.Fecha)
FROM Ingresos i, Usuarios u
WHERE i.idUsuario = u.idUsuario
GROUP BY u.idUsuario, u.apellido, u.nombre
UNION
SELECT nombre, apellido, FechaAlta
FROM Usuarios;
```

- **I.** Se crea y devuelve exactamente lo pedido.
- **II.** Se crea, pero al consultarla devuelve un resultado distinto del solicitado.
- **III.** Se crea, pero da error al consultarla.
- **IV.** La vista no se puede crear.

**Resolución.** En 3.a es **II**. UNION combina el último ingreso de quienes ingresaron con la fecha de alta de todos. Si las fechas difieren, un usuario puede aparecer dos veces. Para corregirla, usá el LEFT JOIN y COALESCE del [ejercicio de último acceso](#usuarios-e-ingresos-último-acceso-diciembre-de-2026) dentro de la vista. Seleccioná `u.nombre, u.apellido` y la fecha calculada, y agrupá por `u.idUsuario, u.nombre, u.apellido, u.FechaAlta` para mantener separados a los homónimos.

#### Alumnos, materias y carreras (09/12/2025)

![Relaciones de Alumno, Alumno_Materia, Materias y Carrera con las columnas usadas en la consulta](diagramas/alumnos-materias-carreras.svg)

Todas las tablas tienen al menos una fila. [Enunciado del 09/12/2025](../03-finales/recopilatorio/2025/final-2025-12-09-practica.jpg)

**3.a. Consigna.** Elegí qué devuelve la consulta y justificá.

```sql
SELECT alu_legajo,
       (SELECT COUNT(am_materia)
        FROM Alumno_Materia
        WHERE am_legajo = alu_legajo
          AND am_nota >= 6 AND YEAR(am_fecha_eval) = 2024)
FROM Alumno;
```

1. La ejecución da error.
2. Devuelve la cantidad de materias que aprobó cada alumno en 2024.
3. Calcula la cantidad de materias aprobadas por alumno en 2024, pero devuelve una cantidad incorrecta de filas.
4. Devuelve solo a los alumnos que aprobaron materias en 2024, junto con las materias que aprobaron.
5. Ninguna de las anteriores.

**3.b. Consigna.** Escribí una consulta **sin subselects** que devuelva por alumno su legajo, apellido y nombre en una sola columna, cantidad de materias que rindió en 2025 y cantidad de carreras en las que fue evaluado en 2025.

**Resolución.** En 3.a es **2** según la interpretación del final. El SELECT exterior da una fila por alumno y la subconsulta devuelve 0 cuando no encuentra aprobaciones. COUNT cuenta filas de aprobación. Si el modelo permite aprobar varias veces la misma materia y se necesitan materias únicas, corresponde COUNT(DISTINCT am_materia). En 3.b, conservá a todos los alumnos y contá materias y carreras distintas.

```sql
-- Motor: SQL Server
SELECT a.alu_legajo,
       CONCAT(a.alu_apellido, ', ', a.alu_nombre) AS Alumno,
       COUNT(DISTINCT am.am_materia) AS MateriasRendidas,
       COUNT(DISTINCT m.mate_carrera) AS CarrerasEvaluadas
FROM Alumno AS a
LEFT JOIN Alumno_Materia AS am ON am.am_legajo = a.alu_legajo
    AND am.am_fecha_eval >= '20250101'
    AND am.am_fecha_eval <  '20260101'
LEFT JOIN Materias AS m ON m.mate_id = am.am_materia
GROUP BY a.alu_legajo, a.alu_apellido, a.alu_nombre;
```

**Trampa:** el filtro por fecha va en el ON para conservar a los alumnos sin evaluaciones de 2025. DISTINCT permite contar materias aunque haya varios intentos y carreras aunque se hayan rendido varias materias de la misma carrera. Si la consigna pidiera cantidad de **rendiciones**, se contaría cada fila de evaluación con `COUNT(am.am_materia)`.

#### Persona y su padre (abril y octubre de 2024)

![Autorreferencia de Persona: su_padre_es apunta a Persona.id](diagramas/persona.svg)

**3.a. Consigna.** Mostrá a las personas que tienen abuelo paterno registrado. Devolvé nombre y apellido tanto de la persona como del abuelo.

**3.b. Consigna.** Listá los padres que tienen al menos un hijo y devolvé su nombre, apellido y cantidad de hijos. [Foto original del 18/10/2024](../03-finales/recopilatorio/2024/final-18-10-24.jpg)

**Resolución.** La tabla se usa varias veces, con alias distintos.

```sql
-- Abuelo paterno de cada persona (el padre del padre)
SELECT p.nombre, p.apellido, a.nombre AS nombre_abuelo, a.apellido AS apellido_abuelo
FROM Persona p
JOIN Persona pa ON p.su_padre_es  = pa.id
JOIN Persona a  ON pa.su_padre_es = a.id;

-- Padres y cantidad de hijos
SELECT pa.nombre, pa.apellido, COUNT(*) AS hijos
FROM Persona pa
JOIN Persona h ON h.su_padre_es = pa.id
GROUP BY pa.id, pa.nombre, pa.apellido;
```

**10/12/2024. Consigna abierta.** Explicá qué devuelve la consulta y qué aparece cuando algún vínculo familiar falta. [Relato del final](<../03-finales/recopilatorio/2024/final 10-12-24.txt>)

```sql
SELECT a.nombre, b.nombre, c.nombre
FROM Persona c
LEFT JOIN Persona b ON c.su_padre_es = b.id
LEFT JOIN Persona a ON b.su_padre_es = a.id;
```

**Resolución.** Devuelve **una fila por persona**, con los nombres en orden (abuelo paterno, padre, persona). Si falta el padre, los dos primeros nombres quedan en NULL. Si hay padre pero falta el abuelo, solo queda en NULL el primero.

#### Envíos: multiplicación de filas (03/03/2026)

**3.a. Consigna.** Con el modelo y la consulta dados, elegí cuál opción describe el resultado. Si ninguna coincide, escribí una opción **E** que explique **qué envíos aparecen, cuántas filas salen por envío y qué cuenta cada columna**.

![Envio al centro, con una relación a MaterialesEnviados y otra a ProductosEnviados por ID_Envio](diagramas/envios.svg)

`1` marca el lado del envío. `0..N` indica que un envío puede tener cero o varias filas en esa tabla hija. Las dos relaciones son independientes.

```sql
SELECT COUNT(m.ID_Material), COUNT(p.ID_Productos)
FROM Envio e, MaterialesEnviados m, ProductosEnviados p
WHERE e.ID_Envio = m.ID_Envio AND e.ID_Envio = p.ID_Envio
GROUP BY e.ID_Envio;
```

| Opción | Filas | Columna 1 | Columna 2 |
| --- | --- | --- | --- |
| A | Una por envío | Cantidad de materiales del envío | Cantidad de productos del envío |
| B | Una por envío con al menos un material **y** un producto | Cantidad de materiales del envío | Cantidad de productos del envío |
| C | Una única fila | Cantidad de materiales de todos los envíos | Cantidad de productos de todos los envíos |
| D | Una por envío con al menos un material **o** un producto | Cantidad de materiales × cantidad de productos del envío | Cantidad de materiales × cantidad de productos del envío |

[Foto original con el diagrama, la consulta y las opciones](../03-finales/recopilatorio/2026/final-2026-03-03.jpg)

**Resolución.** **3.a. Dos relaciones 1 a N.** Envio se une con MaterialesEnviados y con ProductosEnviados por ID_Envio, con JOIN internos. Si un envío tiene M materiales y P productos, genera **M × P filas** antes de agrupar. Para cada envío con al menos un material y un producto, ambos COUNT de las claves devuelven M × P. Con 2 materiales y 3 productos, da **(6, 6)**. Si falta uno de los dos conjuntos, el envío desaparece. En esa mesa la respuesta era agregar una opción que explicara el resultado.

#### Carreras y Caballos: autojoin (28/07/2026)

**3.a. Consigna.** Elegí qué opción describe las filas y los agregados de la consulta, suponiendo que se ejecuta sin errores. Para el análisis, cada fila de Carreras representa una participación y hay como máximo un ganador por carrera.

```sql
SELECT r2.idCarrera, COUNT(*) AS Cantidad,
       SUM(r1.totalApostado) AS Total1, SUM(r2.totalApostado) AS Total2
FROM Carreras AS r1
JOIN Carreras AS r2 ON r1.idCarrera = r2.idCarrera
JOIN Caballos AS h ON r1.idCaballo = h.idCaballo
WHERE r1.posicion = 1
GROUP BY r2.idCarrera;
```

| Opción | Filas | Cantidad | Columnas de totales |
| --- | --- | --- | --- |
| A | Una por carrera donde haya un caballo en posición 1 | Cantidad de caballos de la carrera | Total1 siempre es igual a Total2 |
| B | Una por carrera | Cantidad de caballos de la carrera | Total1 siempre es igual a Total2 |
| C | Una por carrera donde haya un caballo en posición 1 | Cantidad de caballos de la carrera | Total1 no siempre es igual a Total2 |
| D | Una por carrera | Cantidad de caballos de la carrera | Total1 no siempre es igual a Total2 |
| E | Una por carrera donde haya un caballo en posición 1 | Siempre devuelve 1 | Total1 siempre es igual a Total2 |

**Resolución. Opción C.** Una fila por carrera con ganador que coincide en Caballos. El ganador se combina con cada participante de su carrera. Cantidad cuenta a los participantes, Total1 suma la apuesta del ganador **una vez por participante** y Total2 suma las apuestas de todos. Por ejemplo, con apuestas 10, 20 y 30 y ganador con 10, Cantidad = 3, Total1 = 30 y Total2 = 60.

[Enunciado del 28/07/2026](../03-finales/recopilatorio/2026/final-2026-07-28.jpg)

#### Carreras y Caballos: ganadores y apuestas (2019 y febrero de 2026)

![Carreras y Caballos relacionados por IdCarrera en el modelo de 2019](diagramas/carreras-caballos.svg)

Según el enunciado de 2019, hay como máximo un puesto 1 por carrera. Los participantes se insertan con Puesto en NULL y la mesa da por hecho que los registros de ambas tablas se conservan.

**3.a. Consigna.** Escribí una consulta ANSI SQL que devuelva los nombres de los caballos que ganaron las carreras de hoy y que, entre esos ganadores, tengan el menor TotalApostado. Incluí todos los empatados.

[Enunciado de 2019](../03-finales/recopilatorio/2019/2019-Final_25_de_Septiembre.pdf) · [Relato de febrero de 2026](../06-fuentes-actualizacion/telegram-extractos.md#10-de-febrero-de-2026--hashing-aislamiento-y-carreras)

**Resolución.** En 3.a, compará la apuesta de cada ganador con el MIN calculado sobre los ganadores de ese mismo día. Usá una comparación de fecha completa con CURRENT_DATE en ANSI SQL.

#### Numeros (05/03/2024)

El procedimiento de carga deja más de cuatro filas en `Numeros(numero int PRIMARY KEY)`. Para responder, llamá **N** a la cantidad de filas cargadas. [Foto original](../03-finales/recopilatorio/2024/05-03-24.jpg)

**3.a. Consigna.** Elegí cuántas filas devuelve la consulta.

```sql
SELECT 1
FROM Numeros t1, Numeros t2
WHERE t1.numero < t2.numero
GROUP BY t1.numero, t2.numero;
```

- **A.** 1 fila.
- **B.** N filas.
- **C.** N − 1 filas.
- **D.** N² filas.
- **E.** 1 + 2 + … + (N − 1) filas.
- **F.** Ninguna de las anteriores.

**3.b. Consigna.** Reescribí el siguiente SELECT usando una sola tabla en el FROM principal y conservá el resultado.

```sql
SELECT MIN(t1.numero) AS Valor1, MAX(t2.numero) AS Valor2
FROM Numeros t1, Numeros t2
WHERE t1.numero > t2.numero;
```

**Resolución.** En 3.a es **E**. Cada par de números distintos cumple la desigualdad en un solo orden. El GROUP BY deja una fila por par, para un total de N(N − 1)/2. En 3.b, Valor1 es el **segundo más chico** y Valor2 el **segundo más grande**. [Consulta reescrita y ejemplo](../03-finales/resueltos/Final-2024-03-05-resuelto.md#3b-reescribir-la-consulta-con-una-sola-tabla-en-el-from-principal)

#### Alojamientos y Feriados (20/02/2024 y 14/07/2026)

![Columnas de Alojamientos y Feriados con la condición de unión por fecha](diagramas/alojamientos-feriados.svg)

**Consigna.** Hay N feriados registrados del año 2012. El campo Anio coincide con el año de Fecha. Elegí una opción para cada consulta y justificá el máximo de filas que puede devolver. Las opciones son las mismas para 3.a y 3.b. [Foto original](../03-finales/recopilatorio/2024/20-02-24.jpg)

```sql
-- 3.a
SELECT COUNT(*), FechaCheckOut
FROM Alojamientos RIGHT JOIN Feriados ON FechaCheckOut = Fecha AND Anio = 2012
GROUP BY FechaCheckOut
ORDER BY 2;

-- 3.b
SELECT COUNT(*), Fecha
FROM Alojamientos LEFT JOIN Feriados ON FechaCheckOut = Fecha AND Anio = 2012
GROUP BY Fecha
ORDER BY 2;
```

- **I.** N filas.
- **II.** Como máximo N filas.
- **III.** Como máximo N − 1 filas.
- **IV.** N + 1 filas.
- **V.** Como máximo N + 1 filas.
- **VI.** La consulta da error.

**Resolución.** En ambas consultas es **V**. El RIGHT JOIN de 3.a conserva todos los feriados, incluidos los de otros años. Agrupa por cada fecha de 2012 con un check-out y agrega un grupo NULL si quedaron feriados sin pareja. El LEFT JOIN de 3.b conserva todos los alojamientos y agrega un grupo NULL si algún alojamiento no coincide con un feriado de 2012. Si los N feriados tienen fechas diferentes y todos coinciden, una fila adicional sin pareja alcanza el máximo N + 1. Si falta alguna coincidencia, pueden salir menos grupos.

#### País: cinco primeros y cinco últimos (julio de 2022)

![Modelo de País, Provincia y Ciudad del final de julio de 2022](diagramas/paises-provincias-ciudades.svg)

**3.a. Consigna.** País tiene más de 100 filas. Escribí una consulta que devuelva los cinco primeros y los cinco últimos países en orden alfabético por DETALLE. Mostrá las dos columnas de la tabla. Para esta práctica, ordená la salida por detalle y usá el ID para desempatar. [Foto original del final](../03-finales/enunciados/Final-2022-07-Julio.jpg)

**Resolución.**

```sql
-- Motor: SQL Server
SELECT IDPAIS, DETALLE
FROM Pais
WHERE IDPAIS IN (SELECT TOP (5) IDPAIS FROM Pais ORDER BY DETALLE, IDPAIS)
   OR IDPAIS IN (SELECT TOP (5) IDPAIS FROM Pais ORDER BY DETALLE DESC, IDPAIS DESC)
ORDER BY DETALLE, IDPAIS;
```

**Trampa:** cada TOP necesita su propio orden para elegir las filas. El ORDER BY del SELECT principal solo ordena la salida. Los dos IN cumplen la restricción de la cátedra y el segundo criterio (IDPAIS) resuelve empates de nombre. La variante con claves positivas se practica en [claves positivas](#numeros-primeras-y-últimas-cinco-claves-positivas-19052026).

#### Numeros: primeras y últimas cinco claves positivas (19/05/2026)

**3.b. Consigna.** Dada la tabla `Numeros(clave int PRIMARY KEY, valor int)`, escribí una consulta que devuelva las cinco claves positivas más chicas y las cinco claves positivas más grandes.

**Resolución.** Aplicá el filtro **dentro de ambos TOP** para elegir solo claves positivas.

```sql
-- Motor: SQL Server
SELECT clave
FROM dbo.Numeros
WHERE clave IN (
    SELECT TOP (5) clave FROM dbo.Numeros
    WHERE clave > 0 ORDER BY clave ASC
)
OR clave IN (
    SELECT TOP (5) clave FROM dbo.Numeros
    WHERE clave > 0 ORDER BY clave DESC
)
ORDER BY clave;
```

**Trampas:** cada TOP elige su conjunto con su propio orden. El ORDER BY exterior presenta la salida. Si hay menos de diez claves positivas, los extremos pueden solaparse: cada clave se devuelve una vez. La versión con los IN evita el subselect en el FROM que se objetó en la corrección.

[Enunciado del 19/05/2026](../03-finales/recopilatorio/2026/final-2026-05-19.jpg) · [Corrección de mayo](../06-fuentes-actualizacion/telegram-extractos.md#19-de-mayo-de-2026--subconsultas-en-el-from) · [TOP y ORDER BY en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/queries/top-transact-sql)

#### Países: numeración alfabética sin ROW_NUMBER (15/12/2026)

**3.b. Consigna.** Con la tabla `Paises(idPais int PRIMARY KEY, Nombre varchar(50))`, escribí una consulta ANSI SQL que devuelva los países ordenados alfabéticamente con su número de fila. El enunciado prohíbe `ROW_NUMBER()` y las funciones específicas de un motor. [Foto del final del 15/12/2026](../03-finales/recopilatorio/2026/final-2026-12-15.jpg)

**Resolución.** La fila actual ocupa la posición **1 + la cantidad de filas que la preceden**. Usá el mismo orden al contar y al mostrar: nombre, ID para desempatar y nombres NULL al final.

```sql
-- Dialecto: ANSI SQL
SELECT p.idPais, p.Nombre,
       1 + (SELECT COUNT(*)
            FROM Paises q
            WHERE q.Nombre < p.Nombre
               OR (q.Nombre = p.Nombre AND q.idPais < p.idPais)
               OR (p.Nombre IS NULL AND
                   (q.Nombre IS NOT NULL OR q.idPais < p.idPais))) AS numero_fila
FROM Paises p
ORDER BY CASE WHEN p.Nombre IS NULL THEN 1 ELSE 0 END, p.Nombre, p.idPais;
```

**Para escribirlo en el final.** Si aclarás que `Nombre` está informado en todas las filas, alcanza con las dos primeras condiciones del `WHERE` y `ORDER BY p.Nombre, p.idPais`. El `ORDER BY` ordena la salida, y el `COUNT` correlacionado calcula cada número. Con Argentina y dos filas de Brasil, las posiciones son 1, 2 y 3. Contar únicamente nombres menores daría 2 para ambos Brasil.

### Verdadero o falso de SQL

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 45 | COUNT(columna) cuenta los NULL. | **F.** Solo COUNT(\*) cuenta todas las filas |
| 47 | Para hacer UNION, las consultas deben tener la misma cantidad de columnas y tipos compatibles. | **V.** |

### Modelo de la cátedra

Los ejercicios de la guía y de los parciales suelen usar este modelo. La tabla debajo del diagrama sirve para buscar nombres de columnas y claves.

![Diagrama de la base de datos de la cátedra](diagramas/modelo-catedra.png)

[Modelo de datos original de la cursada, para ampliar](../06-fuentes-actualizacion/cursada/modelo-de-datos.pdf)

| Tabla | Columnas | Relaciones |
| --- | --- | --- |
| Cliente | **clie\_codigo**, clie\_razon\_social, clie\_domicilio, clie\_limite\_credito, clie\_vendedor |  |
| Factura | **fact\_tipo, fact\_sucursal, fact\_numero**, fact\_fecha, fact\_cliente, fact\_vendedor, fact\_total, fact\_total\_impuestos | fact\_cliente → Cliente; fact\_vendedor → Empleado |
| Item\_Factura | **item\_tipo, item\_sucursal, item\_numero, item\_producto**, item\_cantidad, item\_precio | (tipo, sucursal, número) → Factura; item\_producto → Producto |
| Producto | **prod\_codigo**, prod\_detalle, prod\_precio, prod\_familia, prod\_rubro, prod\_envase | → Familia, Rubro, Envases |
| Familia / Rubro / Envases | **fami\_id**, fami\_detalle / **rubr\_id**, rubr\_detalle / **enva\_codigo**, enva\_detalle |  |
| Composicion | **comp\_producto, comp\_componente**, comp\_cantidad | ambas → Producto (un combo y cada uno de sus componentes) |
| STOCK | **stoc\_producto, stoc\_deposito**, stoc\_cantidad, stoc\_punto\_reposicion, stoc\_stock\_maximo | → Producto, DEPOSITO |
| DEPOSITO | **depo\_codigo**, depo\_detalle, depo\_domicilio, depo\_encargado, depo\_zona | depo\_encargado → Empleado; depo\_zona → Zona |
| Zona | **zona\_codigo**, zona\_detalle |  |
| Empleado | **empl\_codigo**, empl\_nombre, empl\_apellido, empl\_nacimiento, empl\_ingreso, empl\_tareas, empl\_salario, empl\_comision, empl\_jefe, empl\_departamento | empl\_jefe → Empleado (**autorreferencia**); → Departamento |
| Departamento | **depa\_codigo**, depa\_detalle, depa\_zona | → Zona |

**Uniones que se repiten en todos los ejercicios**

```sql
-- Factura con sus ítems: la PK de Factura tiene TRES campos
FROM Factura f
JOIN Item_Factura i ON i.item_tipo = f.fact_tipo
                   AND i.item_sucursal = f.fact_sucursal
                   AND i.item_numero = f.fact_numero
JOIN Producto p ON p.prod_codigo = i.item_producto

-- Un producto es compuesto si aparece como comp_producto
WHERE p.prod_codigo IN (SELECT comp_producto FROM Composicion)

-- Jefe y empleado (autorreferencia)
FROM Empleado e JOIN Empleado j ON e.empl_jefe = j.empl_codigo
```

- **No unir por claves concatenadas** (`i.item_tipo + i.item_sucursal + i.item_numero = f.fact_tipo + ...`): funciona en la guía pero puede dar falsos positivos si los campos no tienen largo fijo y anula el uso de índices. Compará campo a campo.
- **Cantidad de facturas:** `COUNT(DISTINCT f.fact_tipo + f.fact_sucursal + f.fact_numero)` (acá sí se concatena, para contar la clave compuesta). `COUNT(*)` después de unir con Item\_Factura cuenta ítems, no facturas.
- **Monto vendido:** `SUM(item_cantidad * item_precio)` (sin impuestos). `fact_total` es el total de la factura: no se suma después de unir con los ítems, porque se repite una vez por ítem.
- **"Último año"** en la guía = el último año con datos: `(SELECT MAX(YEAR(fact_fecha)) FROM Factura)` (en la base de la cátedra es 2012).

### Consultas de guía y parcial

Usá **SQL Server** y escribí tu SELECT antes de mirar la resolución. Usá el [modelo de la cátedra](#modelo-de-la-cátedra). [Guía de ejercicios SQL de la cursada](../06-fuentes-actualizacion/cursada/guia-sql.pdf) · [Prácticos de parcial](../05-parciales/Parciales-SQL-resueltos.sql)

#### Consulta 2. Guía 2: artículos vendidos en 2012, ordenados por cantidad vendida

**Consigna.** Listá los artículos que se vendieron en 2012. Mostrá código y detalle, ordenados de mayor a menor por unidades vendidas.

**Resolución.**

```sql
SELECT p.prod_codigo, p.prod_detalle
FROM Producto p
JOIN Item_Factura i ON i.item_producto = p.prod_codigo
JOIN Factura f ON f.fact_tipo = i.item_tipo AND f.fact_sucursal = i.item_sucursal
              AND f.fact_numero = i.item_numero
WHERE YEAR(f.fact_fecha) = 2012
GROUP BY p.prod_codigo, p.prod_detalle
ORDER BY SUM(i.item_cantidad) DESC;
```

**Trampa:** se puede ordenar por un agregado que no está en el SELECT. Sin GROUP BY, cada producto saldría una vez por ítem.

#### Consulta 3. Guía 5: egresos de 2012 mayores que los de 2011

**Consigna.** Mostrá código, detalle y unidades vendidas en 2012 de los productos que vendieron más unidades en 2012 que en 2011. Si un producto no se vendió en 2011, tomá ese total como cero.

**Resolución.**

```sql
SELECT p.prod_codigo, p.prod_detalle, SUM(i.item_cantidad) AS egresos_2012
FROM Producto p
JOIN Item_Factura i ON i.item_producto = p.prod_codigo
JOIN Factura f ON f.fact_tipo = i.item_tipo AND f.fact_sucursal = i.item_sucursal
              AND f.fact_numero = i.item_numero
WHERE YEAR(f.fact_fecha) = 2012
GROUP BY p.prod_codigo, p.prod_detalle
HAVING SUM(i.item_cantidad) > ISNULL((
    SELECT SUM(i2.item_cantidad)
    FROM Item_Factura i2
    JOIN Factura f2 ON f2.fact_tipo = i2.item_tipo AND f2.fact_sucursal = i2.item_sucursal
                   AND f2.fact_numero = i2.item_numero
    WHERE YEAR(f2.fact_fecha) = 2011 AND i2.item_producto = p.prod_codigo), 0);
```

**Trampa (error de la solución original):** sin `ISNULL(…, 0)`, un producto sin ventas en 2011 compara contra NULL y queda afuera, aunque en 2012 haya vendido.

#### Consulta 4. Guía 8: artículos con stock en todos los depósitos y el mayor stock

**Consigna.** Mostrá el nombre de cada producto que tiene stock positivo en todos los depósitos y la mayor cantidad que tiene en un solo depósito.

**Resolución.**

```sql
SELECT p.prod_detalle, MAX(s.stoc_cantidad) AS mayor_stock
FROM Producto p
JOIN STOCK s ON s.stoc_producto = p.prod_codigo
WHERE s.stoc_cantidad > 0
GROUP BY p.prod_codigo, p.prod_detalle
HAVING COUNT(DISTINCT s.stoc_deposito) = (SELECT COUNT(*) FROM DEPOSITO);
```

**Trampa:** "tener stock" es `stoc_cantidad > 0` en el WHERE; sin ese filtro contaría depósitos con stock 0.

#### Consulta 5. Guía 10: los 10 más vendidos y los 10 menos vendidos, con su mejor cliente

**Consigna.** Mostrá código, detalle y código del cliente que más unidades compró de cada producto. Incluí los 10 productos con más unidades vendidas y los 10 con menos, considerando todo el historial. Para esta variante, partí de los productos con alguna venta.

**Resolución.**

```sql
SELECT p.prod_codigo, p.prod_detalle,
       (SELECT TOP 1 f.fact_cliente
        FROM Item_Factura i
        JOIN Factura f ON f.fact_tipo = i.item_tipo AND f.fact_sucursal = i.item_sucursal
                      AND f.fact_numero = i.item_numero
        WHERE i.item_producto = p.prod_codigo
        GROUP BY f.fact_cliente
        ORDER BY SUM(i.item_cantidad) DESC, f.fact_cliente) AS mejor_cliente
FROM Producto p
WHERE p.prod_codigo IN (SELECT TOP 10 item_producto FROM Item_Factura
                        GROUP BY item_producto ORDER BY SUM(item_cantidad) DESC)
   OR p.prod_codigo IN (SELECT TOP 10 item_producto FROM Item_Factura
                        GROUP BY item_producto ORDER BY SUM(item_cantidad) ASC);
```

**Trampa:** los productos que nunca se vendieron no están en Item\_Factura. Si la consigna pide considerarlos como los menos vendidos, la segunda subconsulta debe partir de Producto con LEFT JOIN y ordenar por `ISNULL(SUM(…), 0)` ([consulta 10](#consulta-10-parcial-los-5-más-vendidos-y-los-5-menos-vendidos-de-2012-comparados-con-2011)).

#### Consulta 6. Guía 14: estadística de todos los clientes en el último año, sin NULL

**Consigna.** Para todos los clientes, mostrá código, cantidad de compras, importe promedio, cantidad de productos distintos e importe de la mayor compra. Usá el año más reciente con facturas en la base. Incluí también a quien no compró ese año, con ceros donde corresponda, y ordená por cantidad de compras de mayor a menor.

**Resolución.**

```sql
SELECT c.clie_codigo,
       COUNT(f.fact_numero)       AS compras,        -- COUNT(columna): 0 si no compró
       ISNULL(AVG(f.fact_total), 0) AS promedio,
       (SELECT COUNT(DISTINCT i.item_producto)
        FROM Item_Factura i
        JOIN Factura f2 ON f2.fact_tipo = i.item_tipo AND f2.fact_sucursal = i.item_sucursal
                       AND f2.fact_numero = i.item_numero
        WHERE f2.fact_cliente = c.clie_codigo
          AND YEAR(f2.fact_fecha) = (SELECT MAX(YEAR(fact_fecha)) FROM Factura)) AS productos,
       ISNULL(MAX(f.fact_total), 0) AS mayor_compra
FROM Cliente c
LEFT JOIN Factura f ON f.fact_cliente = c.clie_codigo
                   AND YEAR(f.fact_fecha) = (SELECT MAX(YEAR(fact_fecha)) FROM Factura)
GROUP BY c.clie_codigo
ORDER BY compras DESC;
```

**Trampa:** el filtro del año va en el **ON**. En el WHERE, el LEFT se vuelve INNER y desaparecen los clientes sin compras. `COUNT(*)` daría 1 para un cliente sin compras; `COUNT(f.fact_numero)` da 0. La solución original lo resolvía con un UNION de los clientes sin compras, que también vale.

#### Consulta 7. Guía 15: pares de productos vendidos juntos más de 500 veces

**Consigna.** Mostrá los pares de productos distintos que se vendieron juntos en más de 500 facturas. Devolvé código y detalle de cada producto y cuántas veces apareció el par. Contá cada par una vez por factura, evitá repetirlo en orden invertido y ordená por cantidad de apariciones.

**Resolución.**

```sql
SELECT i1.item_producto AS prod1, p1.prod_detalle AS detalle1,
       i2.item_producto AS prod2, p2.prod_detalle AS detalle2,
       COUNT(*) AS veces
FROM Item_Factura i1
JOIN Item_Factura i2 ON i2.item_tipo = i1.item_tipo AND i2.item_sucursal = i1.item_sucursal
                    AND i2.item_numero = i1.item_numero
                    AND i1.item_producto > i2.item_producto   -- cada par una sola vez
JOIN Producto p1 ON p1.prod_codigo = i1.item_producto
JOIN Producto p2 ON p2.prod_codigo = i2.item_producto
GROUP BY i1.item_producto, p1.prod_detalle, i2.item_producto, p2.prod_detalle
HAVING COUNT(*) > 500
ORDER BY veces;
```

**Trampa:** con `<>` cada par saldría dos veces (A-B y B-A); `>` lo evita y además excluye el par de un producto consigo mismo.

#### Consulta 8. Guía 17: ventas por período YYYYMM y producto, con el mismo mes del año anterior

**Consigna.** Por cada mes y producto con ventas, devolvé el período en formato YYYYMM, código, detalle, unidades vendidas, unidades del mismo mes del año anterior y cantidad de facturas distintas. Usá cero si falta el dato del año anterior. Ordená por período y luego por código de producto.

**Resolución.**

```sql
SELECT CONVERT(char(6), f.fact_fecha, 112) AS periodo,      -- 112 = yyyymmdd
       p.prod_codigo, p.prod_detalle,
       SUM(i.item_cantidad) AS cantidad_vendida,
       ISNULL((SELECT SUM(i2.item_cantidad)
               FROM Item_Factura i2
               JOIN Factura f2 ON f2.fact_tipo = i2.item_tipo AND f2.fact_sucursal = i2.item_sucursal
                              AND f2.fact_numero = i2.item_numero
               WHERE i2.item_producto = p.prod_codigo
                 AND YEAR(f2.fact_fecha) = YEAR(f.fact_fecha) - 1
                 AND MONTH(f2.fact_fecha) = MONTH(f.fact_fecha)), 0) AS ventas_anio_ant,
       COUNT(DISTINCT f.fact_tipo + f.fact_sucursal + f.fact_numero) AS cant_facturas
FROM Producto p
JOIN Item_Factura i ON i.item_producto = p.prod_codigo
JOIN Factura f ON f.fact_tipo = i.item_tipo AND f.fact_sucursal = i.item_sucursal
              AND f.fact_numero = i.item_numero
GROUP BY CONVERT(char(6), f.fact_fecha, 112), YEAR(f.fact_fecha), MONTH(f.fact_fecha),
         p.prod_codigo, p.prod_detalle
ORDER BY periodo, p.prod_codigo;
```

**Trampa:** `CONCAT(YEAR(f), MONTH(f))` da 20125 en lugar de 201205 (falta el cero). Una subconsulta en el SELECT solo puede usar columnas que estén en el GROUP BY (por eso se agrupa también por YEAR y MONTH).

#### Consulta 9. Parcial 1/7/2023: clientes que compraron en 2 años consecutivos

**Consigna.** Elegí clientes con compras en al menos dos años consecutivos de su historial. Mostrá código, razón social, cantidad de rubros distintos comprados en todo el historial y cantidad de productos compuestos distintos comprados en 2012. Ordená por cantidad histórica de facturas, de menor a mayor.

**Resolución.**

```sql
SELECT c.clie_codigo, c.clie_razon_social,
       COUNT(DISTINCT p.prod_rubro) AS rubros,
       (SELECT COUNT(DISTINCT i2.item_producto)
        FROM Item_Factura i2
        JOIN Factura f2 ON f2.fact_tipo = i2.item_tipo AND f2.fact_sucursal = i2.item_sucursal
                       AND f2.fact_numero = i2.item_numero
        WHERE f2.fact_cliente = c.clie_codigo AND YEAR(f2.fact_fecha) = 2012
          AND i2.item_producto IN (SELECT comp_producto FROM Composicion)) AS compuestos_2012
FROM Cliente c
JOIN Factura f ON f.fact_cliente = c.clie_codigo
JOIN Item_Factura i ON i.item_tipo = f.fact_tipo AND i.item_sucursal = f.fact_sucursal
                   AND i.item_numero = f.fact_numero
JOIN Producto p ON p.prod_codigo = i.item_producto
WHERE EXISTS (SELECT 1
              FROM Factura fa
              JOIN Factura fb ON fb.fact_cliente = fa.fact_cliente
                             AND YEAR(fb.fact_fecha) = YEAR(fa.fact_fecha) + 1
              WHERE fa.fact_cliente = c.clie_codigo)
GROUP BY c.clie_codigo, c.clie_razon_social
ORDER BY COUNT(DISTINCT f.fact_tipo + f.fact_sucursal + f.fact_numero) ASC;
```

**Trampa:** la solución original filtraba en el WHERE las facturas de los años consecutivos, y entonces contaba rubros y facturas solo de esos años. La condición "compró en 2 años consecutivos" es sobre el **cliente**: va en un EXISTS y el resto se calcula sobre toda su historia.

#### Consulta 10. Parcial: los 5 más vendidos y los 5 menos vendidos de 2012, comparados con 2011

**Consigna.** Mostrá los cinco productos más vendidos y los cinco menos vendidos de 2012 por unidades. Incluí los que no vendieron como candidatos con cero unidades y desempatá por detalle en orden alfabético. Devolvé código, detalle del envase y la comparación con las unidades vendidas en 2011 («Más ventas» o «Menos ventas»). Para practicar el empate entre años, agregá «Igual» si ambos totales coinciden.

**Resolución.**

```sql
WITH Ventas AS (
    SELECT p.prod_codigo, p.prod_detalle, p.prod_envase,
           SUM(CASE WHEN YEAR(f.fact_fecha) = 2012 THEN i.item_cantidad ELSE 0 END) AS ventas_2012,
           SUM(CASE WHEN YEAR(f.fact_fecha) = 2011 THEN i.item_cantidad ELSE 0 END) AS ventas_2011
    FROM Producto p
    LEFT JOIN Item_Factura i ON i.item_producto = p.prod_codigo
    LEFT JOIN Factura f ON f.fact_tipo = i.item_tipo AND f.fact_sucursal = i.item_sucursal
                      AND f.fact_numero = i.item_numero
    GROUP BY p.prod_codigo, p.prod_detalle, p.prod_envase
)
SELECT v.prod_codigo, e.enva_detalle,
       CASE WHEN v.ventas_2012 > v.ventas_2011 THEN 'Más ventas'
            WHEN v.ventas_2012 < v.ventas_2011 THEN 'Menos ventas'
            ELSE 'Igual' END AS comparacion
FROM Ventas v
LEFT JOIN Envases e ON e.enva_codigo = v.prod_envase
WHERE v.prod_codigo IN (SELECT TOP (5) prod_codigo FROM Ventas
                        ORDER BY ventas_2012 DESC, prod_detalle, prod_codigo)
   OR v.prod_codigo IN (SELECT TOP (5) prod_codigo FROM Ventas
                        ORDER BY ventas_2012 ASC, prod_detalle, prod_codigo);
```

**Trampa:** para que un producto sin ventas cuente como 0 hay que partir de Producto con LEFT JOIN y sumar solo los ítems de facturas de 2012.

#### Consulta 11. Parcial: estadística por rubro y trimestre, sin productos compuestos

**Consigna.** Por cada rubro y número de trimestre, mostrá detalle del rubro, trimestre, cantidad de facturas distintas y productos distintos vendidos. Excluí las ventas de productos compuestos. Agrupá todos los años juntos para tener hasta cuatro filas por rubro. Incluí solo grupos con más de 100 facturas y ordená por rubro y cantidad de facturas descendente.

**Resolución.**

```sql
SELECT r.rubr_detalle,
       DATEPART(QUARTER, f.fact_fecha) AS trimestre,
       COUNT(DISTINCT f.fact_tipo + f.fact_sucursal + f.fact_numero) AS facturas,
       COUNT(DISTINCT i.item_producto) AS productos_distintos
FROM Rubro r
JOIN Producto p ON p.prod_rubro = r.rubr_id
JOIN Item_Factura i ON i.item_producto = p.prod_codigo
JOIN Factura f ON f.fact_tipo = i.item_tipo AND f.fact_sucursal = i.item_sucursal
              AND f.fact_numero = i.item_numero
WHERE p.prod_codigo NOT IN (SELECT comp_producto FROM Composicion)
GROUP BY r.rubr_detalle, DATEPART(QUARTER, f.fact_fecha)
HAVING COUNT(DISTINCT f.fact_tipo + f.fact_sucursal + f.fact_numero) > 100
ORDER BY r.rubr_detalle, facturas DESC;
```

**Trampas (errores de la solución original):** armaba trimestres de 4 meses (eso da 3 períodos, no 4) y no excluía los productos compuestos, que la consigna pedía dejar afuera.

#### Consulta 12. Parcial: los 10 clientes que más compraron en 2012 atendidos por 3 vendedores distintos

**Consigna.** Entre los clientes atendidos en 2012 por tres vendedores distintos, elegí los diez con más compras por cantidad de facturas de ese año. Mostrá razón social, cantidad de productos distintos comprados en 2012 y unidades compradas en el primer semestre. Desempatá por código de cliente.

**Resolución.**

```sql
SELECT TOP 10 c.clie_razon_social,
       COUNT(DISTINCT i.item_producto) AS productos_2012,
       SUM(CASE WHEN MONTH(f.fact_fecha) <= 6 THEN i.item_cantidad ELSE 0 END) AS unidades_1er_semestre
FROM Cliente c
JOIN Factura f ON f.fact_cliente = c.clie_codigo
JOIN Item_Factura i ON i.item_tipo = f.fact_tipo AND i.item_sucursal = f.fact_sucursal
                   AND i.item_numero = f.fact_numero
WHERE YEAR(f.fact_fecha) = 2012
GROUP BY c.clie_codigo, c.clie_razon_social
HAVING COUNT(DISTINCT f.fact_vendedor) = 3
ORDER BY COUNT(DISTINCT f.fact_tipo + f.fact_sucursal + f.fact_numero) DESC, c.clie_codigo;
```

**Trampa (error de la solución original):** usaba `HAVING COUNT(DISTINCT fact_vendedor) >= 1`, que no filtra nada. El semestre se resuelve con un SUM condicional, sin otra subconsulta.

#### Consulta 13. Parcial 25/6: productos sin stock en un depósito y con stock sobre el punto de reposición en otro

**Consigna.** Por cada registro de STOCK con cantidad cero o NULL, mostrá código y detalle del producto, domicilio de ese depósito y cantidad de depósitos donde el producto supera su punto de reposición. Incluí la fila solo si al menos otro depósito supera dicho punto. Ordená por código de producto.

**Resolución.**

```sql
SELECT s1.stoc_producto, p.prod_detalle, d.depo_domicilio,
       (SELECT COUNT(*) FROM STOCK s2
        WHERE s2.stoc_producto = s1.stoc_producto
          AND s2.stoc_cantidad > s2.stoc_punto_reposicion) AS depositos_sobre_reposicion
FROM STOCK s1
JOIN Producto p ON p.prod_codigo = s1.stoc_producto
JOIN DEPOSITO d ON d.depo_codigo = s1.stoc_deposito
WHERE ISNULL(s1.stoc_cantidad, 0) = 0
  AND EXISTS (SELECT 1 FROM STOCK s3
              WHERE s3.stoc_producto = s1.stoc_producto
                AND s3.stoc_deposito <> s1.stoc_deposito
                AND s3.stoc_cantidad > s3.stoc_punto_reposicion)
ORDER BY s1.stoc_producto;
```

**Trampa:** "0 o NULL" se resuelve con `ISNULL(x, 0) = 0`; `x = 0` sola deja afuera los NULL.

## 2. Transacciones y concurrencia

### ACID

Son las reglas básicas que debe cumplir un motor. Un DBMS que soporta ACID se considera **transaccional**.

| Propiedad | Qué garantiza |
| --- | --- |
| **Atomicidad** | Una operación (o un conjunto de comandos agrupados en una transacción) se ejecuta **completa o no se ejecuta**. Ante un error se vuelve al último estado seguro, como si nunca se hubiera ejecutado |
| **Consistencia** | La BD pasa de un **estado consistente a otro consistente**: se respetan las reglas de integridad (por ejemplo, no quedan FK apuntando a filas inexistentes). Si algo quedaría inconsistente, no se ejecuta |
| **Aislamiento (Isolation)** | Las transacciones concurrentes sobre los mismos datos son **independientes** entre sí y no se pisan. El motor separa sesiones y permisos y aplica **niveles de aislamiento** |
| **Durabilidad** | Una vez confirmada (COMMIT), la operación **persiste** aunque falle el sistema. Incluye almacenamiento, backup y recuperación |

*Los resúmenes solo nombran las anomalías. Lo que sigue (niveles, bloqueos, deadlock) es complemento estándar para SQL Server, el motor de los finales.*

**Transacción:** unidad lógica de trabajo que cumple ACID. Todo cambio de datos se hace dentro de una transacción, implícita (autocommit, una por sentencia) o explícita (`BEGIN TRANSACTION`).

- **COMMIT:** confirma los cambios, los hace durables y **libera los bloqueos**.
- **ROLLBACK:** deshace todo lo hecho desde el inicio de la transacción (o el último COMMIT), como si nunca hubiera ocurrido, y libera los bloqueos.
- **Anidamiento en SQL Server:** cada `BEGIN TRAN` suma 1 a `@@TRANCOUNT` y cada `COMMIT` resta 1; recién se confirma de verdad cuando llega a 0. Un `ROLLBACK` (sin savepoint) **deshace todo** y deja `@@TRANCOUNT` en 0. `SAVE TRANSACTION nombre` permite un rollback parcial hasta ese punto.

### Anomalías de concurrencia

| Anomalía | Qué pasa |
| --- | --- |
| **Lectura sucia** (dirty read) | T1 lee una fila modificada por T2 que **todavía no hizo COMMIT**. Si T2 hace rollback, T1 leyó un dato que nunca existió |
| **Lectura no repetible** | T1 lee una fila dos veces y obtiene **valores distintos**, porque T2 la modificó (y confirmó) en el medio |
| **Lectura fantasma** | T1 ejecuta dos veces el mismo SELECT con un filtro y la segunda vez **aparecen o desaparecen filas**, porque T2 insertó o borró filas que cumplen el filtro |
| **Actualización perdida** (lost update) | T1 y T2 leen el mismo valor y ambas lo actualizan; el cambio de una pisa al de la otra |

### Niveles de aislamiento (SQL Server)

| Nivel | Lectura sucia | No repetible | Fantasma | Cómo lo logra |
| --- | --- | --- | --- | --- |
| READ UNCOMMITTED | Puede ocurrir | Puede ocurrir | Puede ocurrir | Las lecturas no piden bloqueo compartido (equivale a NOLOCK) |
| **READ COMMITTED** (por defecto) | Evita | Puede ocurrir | Puede ocurrir | Bloqueo S solo mientras lee la fila; lo suelta enseguida |
| REPEATABLE READ | Evita | Evita | Puede ocurrir | Bloqueo S sobre lo leído **hasta el fin de la transacción** |
| SERIALIZABLE | Evita | Evita | Evita | Bloqueo S hasta el fin **más bloqueo de rango** (key-range), que impide insertar filas que cumplan el filtro |
| SNAPSHOT | Evita | Evita | Evita | Versionado de filas (lee la versión confirmada al inicio); no bloquea lecturas. Requiere `ALLOW_SNAPSHOT_ISOLATION` |

- A mayor aislamiento, **menos anomalías** pero **más bloqueos y menos concurrencia**.
- Sintaxis: `SET TRANSACTION ISOLATION LEVEL SERIALIZABLE`. Rige para toda la sesión hasta que se cambie. Si se ejecuta dentro de un SP o trigger, al terminar el objeto vuelve el nivel que tenía la sesión.
- **"En un SP, dentro de una transacción no se puede cambiar el nivel de aislamiento": Falso.** SQL Server permite cambiarlo en cualquier momento de la transacción. Lo leído después del cambio queda protegido con las reglas del nivel nuevo y lo leído antes, con las del anterior. La única excepción es pasar a SNAPSHOT a mitad de una transacción: falla y hace rollback.
- **Las escrituras siempre** toman bloqueo exclusivo y lo mantienen **hasta el fin de la transacción**, en cualquier nivel.

### Bloqueos (locks)

| Bloqueo | Lo toma | Para qué |
| --- | --- | --- |
| **S** (compartido, shared) | Lecturas (SELECT) | Varios pueden leer a la vez; nadie puede escribir mientras tanto |
| **X** (exclusivo) | Escrituras (INSERT, UPDATE, DELETE) | Solo uno; nadie más puede leer (salvo READ UNCOMMITTED) ni escribir |
| **U** (de actualización) | UPDATE mientras busca las filas | Compatible con S pero no con otro U; después se convierte en X. Existe para evitar el deadlock de conversión |

**Compatibilidad** (¿se puede otorgar el pedido si ya hay otro bloqueo tomado?):

| Pedido \\ Ya tomado | S | U | X |
| --- | --- | --- | --- |
| S | Sí | Sí | No (espera) |
| U | Sí | No | No |
| X | **No (espera)** | No | No |

**Granularidad:** fila, página, tabla. El motor puede **escalar** muchos bloqueos de fila a uno de tabla. También existen bloqueos intencionales (IS, IX) en los niveles superiores.

### Deadlock (abrazo mortal)

Dos (o más) transacciones **se esperan mutuamente**: A tiene un recurso que B necesita y B tiene uno que A necesita. Nadie puede avanzar. El motor lo detecta, elige una **víctima** (la de menor costo de deshacer o la de menor `DEADLOCK_PRIORITY`), le hace **ROLLBACK** con el **error 1205** y la otra continúa.

- **Caso típico del final:** con SERIALIZABLE o REPEATABLE READ, A y B leen la misma fila (ambas toman S), después ambas intentan UPDATE (necesitan X). Cada una espera a que la otra suelte su S: deadlock.
- **Prevención:** acceder a los recursos siempre en el mismo orden, transacciones cortas, el nivel de aislamiento más bajo que alcance, o leer con `UPDLOCK` (bloqueo U) cuando se va a actualizar.
- **Bloqueo ≠ deadlock:** en un bloqueo simple, una transacción espera hasta que la otra termina y después sigue.

### Práctica de concurrencia

#### Método para cualquier línea de tiempo A/B

1. **Anotá el nivel de aislamiento** de cada transacción y cuánto dura su bloqueo de lectura: READ UNCOMMITTED no bloquea; READ COMMITTED suelta el S al terminar la lectura; REPEATABLE READ y SERIALIZABLE lo mantienen hasta el COMMIT o ROLLBACK (SERIALIZABLE, además, por rango). Las escrituras siempre toman X hasta el final.
2. **Recorré tiempo por tiempo** y escribí en una tabla qué bloqueos tiene cada una sobre la fila.
3. En cada sentencia preguntate si el bloqueo que pide es **compatible** con lo que tiene la otra (S con S sí; X con cualquiera, no). Si no, **espera**, y todo lo que sigue de esa transacción se corre.
4. Si **las dos esperan a la otra**: **deadlock**. El motor elige una víctima, le hace ROLLBACK (error 1205) y la otra sigue.
5. Calculá el **valor final** teniendo en cuenta qué se confirmó y qué se deshizo.

Los cuatro ejercicios son de respuesta abierta. Usá SQL Server con READ COMMITTED basado en bloqueos. Cada caso parte de una sola fila en STOCK, con id 1, id_producto 1 y cantidad 100. Cuando una sesión espera, sus pasos posteriores también quedan pendientes.

#### Ejercicio 1: final de marzo 2022, adaptación (SERIALIZABLE)

**Consigna.** Indicá qué lee cada sesión, en qué paso aparece una espera o un interbloqueo y cuánto queda de stock para cada posible víctima. En cada tiempo, las dos instrucciones se intentan en paralelo.

La foto disponible muestra la secuencia y se corta antes de las opciones. Por eso la práctica usa una pregunta abierta. [Primera página del final](../03-finales/enunciados/Final-2022-03-Marzo-pag1.jpg)

| Tiempo | Transacción A | Transacción B |
| --- | --- | --- |
| 0 | SET TRANSACTION ISOLATION LEVEL SERIALIZABLE | SET TRANSACTION ISOLATION LEVEL SERIALIZABLE |
| 1 | BEGIN TRANSACTION | BEGIN TRANSACTION |
| 2 | Lee la cantidad del producto 1 | Lee la cantidad del producto 1 |
| 3 | Intenta restarle una unidad al producto 1 | Intenta restarle una unidad al producto 1 |
| 4 | COMMIT | ROLLBACK |

#### Ejercicio 2: la misma secuencia con READ COMMITTED

**Consigna.** Repetí la secuencia del ejercicio 1 con ambas sesiones en READ COMMITTED. A solicita su UPDATE antes que B. Marcá cuándo se libera cada bloqueo de lectura, cuándo actualiza B y cuál es la cantidad final. ¿Cuánto quedaría si B hiciera COMMIT en vez de ROLLBACK?

#### Ejercicio 3: lectura sucia con READ UNCOMMITTED

**Consigna.** Determiná qué lee B, cuándo lo lee y qué cantidad queda confirmada. Volvé a resolverlo con B en READ COMMITTED.

| Tiempo | A (READ COMMITTED) | B (READ UNCOMMITTED) |
| --- | --- | --- |
| 1 | BEGIN TRANSACTION y actualiza la cantidad de 100 a 50 | |
| 2 | | Lee la cantidad del producto 1 |
| 3 | ROLLBACK | |

#### Ejercicio 4: lectura no repetible y fantasma

**Consigna.** Para cada uno de los niveles READ COMMITTED, REPEATABLE READ y SERIALIZABLE de A, indicá si B puede insertar, qué devuelve la segunda lectura de A y si aparece un fantasma. Suponé que A mantiene abierta la transacción hasta después de la segunda lectura.

| Tiempo | Transacción A | Transacción B |
| --- | --- | --- |
| 1 | BEGIN TRANSACTION y cuenta las filas con cantidad > 50 | |
| 2 | | Abre una transacción, inserta otro producto con cantidad 80 e intenta confirmar |
| 3 | Repite el mismo COUNT | |

**Variante.** A lee dos veces la cantidad de la fila con id 1. Entre ambas lecturas, B intenta cambiarla a 70 y confirmar, sin insertar filas. ¿Qué niveles permiten que A lea dos cantidades diferentes?

#### Resoluciones de concurrencia

**1. SERIALIZABLE.** Ambas leen 100 y conservan sus S. Cada UPDATE espera el S de la otra sesión: hay interbloqueo. SQL Server elige una víctima y revierte su transacción con error 1205. Si la víctima es B, A resta una unidad y confirma: queda **99**. Si la víctima es A, B resta una unidad y después la revierte: queda **100**.

**2. READ COMMITTED.** Ambas leen 100 y liberan sus S al terminar cada lectura. A actualiza primero y mantiene el X hasta confirmar 99. B espera ese X y recién después descuenta una unidad sobre el 99 confirmado. El ROLLBACK de B deja **99**. Si B confirma, queda **98**. Si B hubiese calculado 99 en su programa a partir del 100 inicial y enviado ese valor fijo, se perdería el descuento de A.

**3. READ UNCOMMITTED.** B lee **50** en el tiempo 2 mientras el cambio está sin confirmar. A lo revierte y queda **100**. Es una lectura sucia. Con READ COMMITTED, B espera el X de A y después lee 100.

**4. Fantasma.** El primer COUNT devuelve 1 en los tres casos.

| Nivel de A | INSERT de B en el tiempo 2 | Segunda lectura de A |
| --- | --- | --- |
| READ COMMITTED | Inserta y confirma | 2, aparece un fantasma |
| REPEATABLE READ | Inserta y confirma, los S se mantienen sobre las filas ya leídas | 2, aparece un fantasma |
| SERIALIZABLE | Espera hasta el fin de A por el bloqueo de rango | 1 |

En la variante, con READ COMMITTED A lee primero 100 y luego 70 (**lectura no repetible**). Con REPEATABLE READ o SERIALIZABLE, B espera el S de A y la segunda lectura también devuelve 100.

#### Producto 1: REPEATABLE READ (03/03/2026)

**3.b. Consigna.** Las dos transacciones corren con `REPEATABLE READ`. Según la secuencia, elegí qué sucede.

| Tiempo | Transacción A | Transacción B |
| --- | --- | --- |
| 0 | `BEGIN TRANSACTION` | `BEGIN TRANSACTION` |
| 1 | `SELECT * FROM product WHERE id = 1` | |
| 2 | | `SELECT * FROM product WHERE id = 1` |
| 3 | | `UPDATE product SET detalle = 'Y'` |
| 4 | `UPDATE product SET detalle = 'X' WHERE id = 1` | |
| 5 | `COMMIT` | `COMMIT` |

1. Se modifica solamente el producto 1 y su detalle queda en X.
2. Se modifica solamente el producto 1 y su detalle queda en Y.
3. Se genera un interbloqueo.
4. El DBMS genera un error.
5. Ninguna de las anteriores.

**Resolución.** **3.b. Opción 3.** A y B leen el producto 1 y conservan sus bloqueos compartidos (S). B intenta UPDATE y espera a que A libere su S. Luego A intenta UPDATE del mismo producto y espera a B. Hay **interbloqueo** y el motor revierte una transacción víctima. La misma secuencia con SERIALIZABLE conserva los bloqueos de lectura y también puede provocar el ciclo. Si una transacción ya liberó su bloqueo, volvé a dibujar la secuencia antes de responder.

[Enunciado del 03/03/2026](../03-finales/recopilatorio/2026/final-2026-03-03.jpg) · [Guía de interbloqueos de SQL Server](https://learn.microsoft.com/en-us/sql/relational-databases/sql-server-deadlocks-guide)

#### Saldo sin confirmar (19/05/2026)

**3.a. Consigna.** T1 modifica el saldo de un cliente y T2 lee ese saldo antes de que T1 termine. Si T1 hace ROLLBACK, elegí cómo se llama lo que ocurrió. Justificá también si tu respuesta cambia en caso de que T1 haga COMMIT.

- **I.** Lectura repetible.
- **II.** Lectura sucia.
- **III.** Lectura fantasma.
- **IV.** Interbloqueo.
- **V.** Ninguna de las anteriores.

**Resolución. Opción II.** T2 leyó un cambio todavía sin confirmar. El ROLLBACK descarta el saldo que leyó. Si T1 confirma después de esa lectura, el saldo sí queda persistido, pero en el momento en que T2 lo leyó seguía sin confirmar.

[Enunciado del 19/05/2026](../03-finales/recopilatorio/2026/final-2026-05-19.jpg)

#### INSERT y clave primaria duplicada (30/07/2024)

**3.b. Consigna.** Con el modelo País–Provincia de [País: cinco primeros y cinco últimos](#país-cinco-primeros-y-cinco-últimos-julio-de-2022), elegí qué pasa al ejecutar esta secuencia. Suponé que las sentencias son válidas y que esas claves todavía no existen. [Foto del final](<../03-finales/recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) · [Corrección de la cátedra](<../03-finales/recopilatorio/2024/FINAL 30-07-24/resolucionCatedra.txt>) · El 3.a de este final está en [Borrado de provincia en cascada](#borrado-de-provincia-en-cascada-30072024).

| Tiempo | Proceso A | Proceso B |
| --- | --- | --- |
| 1 | BEGIN TRANSACTION | BEGIN TRANSACTION |
| 2 | Inserta el país 1000 | SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED |
| 3 | Inserta la provincia 1000 del país 1000 | Intenta insertar el país 1000 |
| 4 | COMMIT | COMMIT |

- **A.** B ingresa el país 1000 porque su transacción está sin confirmar.
- **B.** A no ingresa el país 1000 porque B lo bloquea.
- **C.** Se registra la provincia y el país queda sin registrar por un interbloqueo.
- **D.** Se registra el país, pero la provincia queda sin registrar porque A aborta por un error de PK.
- **E.** Ninguna de las anteriores.

**Resolución.** La cátedra marcó **E**. **B espera** el bloqueo exclusivo que A tiene por el INSERT del país. Cuando A confirma, quedan registrados tanto el país como la provincia. En ese momento **B falla por PK duplicada**. READ UNCOMMITTED permite lecturas sin esperar ese bloqueo, pero las escrituras siguen sometidas a él.

### Verdadero o falso de concurrencia

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 3 | En un stored procedure, dentro de una transacción no se puede cambiar el nivel de aislamiento. *(final)* | **F.** En SQL Server se puede cambiar en cualquier momento; lo leído después usa el nivel nuevo. La única excepción es pasar a SNAPSHOT a mitad de una transacción |
| 42 | Un DBMS que cumple ACID puede considerarse transaccional. | **V.** |
| 51 | Con READ COMMITTED no pueden ocurrir lecturas fantasma. | **F.** Evita solo la lectura sucia; el fantasma lo evita SERIALIZABLE (o SNAPSHOT) |
| 52 | En SQL Server, las escrituras toman bloqueo exclusivo hasta el fin de la transacción, en cualquier nivel de aislamiento. | **V.** |
| 53 | Ante un deadlock, el motor espera indefinidamente. | **F.** Lo detecta, elige una víctima y le hace rollback (error 1205) |
| — | SERIALIZABLE es el único nivel que evita las lecturas fantasma (27/02/2024) | **V** entre los cuatro niveles estándar (SNAPSHOT, propio de SQL Server, también las evita) |

### Desarrollo de transacciones

Escribí tu respuesta dentro del límite de la mesa. Comparala con el modelo.

#### Desarrollo 3. Explique las propiedades ACID

*(final julio 2022)*\
Son las reglas que debe cumplir un motor para ser transaccional. Atomicidad: una transacción se ejecuta completa o no se ejecuta; ante un error se vuelve al último estado seguro, como si nunca hubiera ocurrido. Consistencia: la base pasa de un estado consistente a otro, respetando las reglas de integridad (PK, FK, CHECK); si algo quedaría inconsistente, no se ejecuta. Aislamiento: las transacciones concurrentes no se interfieren; el motor separa sesiones y aplica niveles de aislamiento (READ UNCOMMITTED, READ COMMITTED, REPEATABLE READ, SERIALIZABLE) que evitan lecturas sucias, no repetibles y fantasmas a costa de más bloqueos. Durabilidad: lo confirmado con COMMIT persiste aunque falle el sistema, gracias a los logs, los backups y el recovery. Ejemplo: en una transferencia bancaria, el débito y el crédito se hacen los dos o ninguno (A), el saldo total no cambia (C), otro usuario no ve el dinero "en el aire" (I) y después del COMMIT la transferencia no se pierde (D).

## 3. Objetos, integridad y seguridad

### Seguridad, permisos e integridad

1. **Seguridad:** qué se puede hacer y qué no. Lenguajes: **DDL** (define estructuras: CREATE, ALTER, DROP; no toca datos), **DML** (manipula datos: SELECT, INSERT, UPDATE, DELETE) y **DCL** (permisos: `GRANT` o `REVOKE` permiso ON objeto TO usuario o rol). Permisos: de conexión (el básico), de creación de objetos, sobre tablas (select, insert, update, delete, alter, drop, truncate), sobre vistas, sobre SP y funciones (exec, alter, drop), sobre índices y triggers (create, alter, drop) y permisos para dar permisos. Regla: al usuario se le da permiso solo sobre lo que tiene que ver.
2. **Integridad:** reglas que los datos deben cumplir:
   - **De entidad:** la PK es única y no nula (constraint PRIMARY KEY).
   - **Referencial:** toda FK es nula o existe como PK en la tabla referenciada (constraint FOREIGN KEY). Si se quiere borrar una PK referenciada, el motor cancela la operación.
   - **Semántica:** los datos respetan el dominio y las reglas de negocio (edad no negativa, email con @, nombre no nulo). Se implementa con CHECK, tipo de dato, DEFAULT, UNIQUE y NOT NULL.
   - **Objetos para dar integridad**, en orden de preferencia: (1) **constraints**; (2) **SP, funciones y triggers**; (3) **vistas con WITH CHECK OPTION**.

### Objetos de base de datos

| Objeto | Qué es | Claves para V/F |
| --- | --- | --- |
| **Tabla** | Almacena los datos en filas y columnas | Conviene que esté indexada por su PK |
| **Tabla temporal** | Datos de existencia temporal. `#tabla` es **local** (solo la sesión actual); `##tabla` es **global** (visible para todas las sesiones mientras exista la que la creó) | No se registra en el diccionario de datos; no se puede alterar, pero sí borrar y crearle índices temporales. Uso: guardar resultados intermedios de consultas muy grandes o datos que un ciclo debe leer |
| **Vista** | Tabla **virtual** definida por un SELECT sobre tablas o vistas (incluso de otra BD) | **No ocupa espacio ni guarda datos**; es **dinámica** (la misma vista da resultados distintos en momentos distintos). Usos: ocultar complejidad, **seguridad** (el usuario ve la vista sin tener permiso sobre las tablas; ocultar columnas o filas) y **compatibilidad** (emular una tabla vieja cuyo esquema cambió). Con `WITH CHECK OPTION` impide insertar o modificar filas que no cumplan su WHERE. El apunte afirma que no se le pueden crear índices (SQL Server sí admite vistas indexadas, que en la práctica son materializadas) |
| **Snapshot o vista materializada** | Guarda el SELECT **y su resultado** (la "foto"); se actualiza con un **refresh** periódico | A diferencia de la vista, muestra los datos de la última foto, no los actuales. Ejemplo: publicaciones de Mercado Libre |
| **Índice** | Estructura que acelera las búsquedas. Si es único, exige unicidad | **Clustered:** sus hojas contienen las filas de la tabla, como máximo uno por tabla. **Non-clustered:** estructura aparte que lleva a las filas; puede haber varios |
| **IOT** (Index Organized Table) | **Tabla e índice a la vez**: árbol B cuyas hojas guardan el **registro completo** en vez de un puntero | Se accede en orden secuencial o por el índice |
| **Secuencia / IDENTITY** | **Autonumeración** | Respuesta a "mencione un modo de autonumerar una tabla": columna `IDENTITY(1,1)` o un objeto `SEQUENCE` con `NEXT VALUE FOR` |
| **Sinónimo** | Alias permanente de un objeto |  |
| **DBLink** | Conexión de una BD a otra | **Unidireccional**: para ambos sentidos hacen falta dos |
| **DTS** (Data Transformation Services) | Proceso que genera o lee archivos para cargar o exportar datos | Antecesor de las herramientas ETL |
| **Package** | Paquete que agrupa objetos (por ejemplo, todos los SP de clientes) | Concepto de Oracle |
| **Constraint** | Restricción declarativa de integridad: PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, DEFAULT, NOT NULL | Un CHECK puede comparar **dos columnas de la misma fila**, por ejemplo `fechaResolucion >= fechaInicio`. Para exigir que ambas existan, agregá NOT NULL según la regla de negocio |
| **Función** | Del motor (agregadas: SUM, COUNT; escalares: YEAR, ISNULL) o **de usuario**: **escalar** (devuelve un valor) o **de tabla** (devuelve una tabla) | Se puede usar dentro de un SELECT; **no puede modificar datos** (ni INSERT, UPDATE o DELETE sobre tablas, ni transacciones) |
| **Stored procedure** | Código guardado en el motor que se ejecuta con `EXEC`; recibe parámetros de entrada y salida (`OUTPUT`) | **No se puede ejecutar dentro de un SELECT**. Puede modificar datos y manejar transacciones |
| **Trigger** | Código que se dispara **solo** ante un evento (INSERT, UPDATE, DELETE) sobre una tabla | Ver abajo |
| **Cursor** | Recorre fila por fila el resultado de un SELECT (DECLARE, OPEN, FETCH, CLOSE, DEALLOCATE) | Es lento; usarlo solo cuando hay que procesar fila por fila |

#### Triggers en detalle

- **Tipos en SQL Server:** `AFTER` (o `FOR`): corre después de la sentencia, cuando ya pasaron las constraints. `INSTEAD OF`: corre **en lugar de** la sentencia y es el trigger el que debe hacer (o no) la operación. SQL Server **no tiene BEFORE**.
- **Tablas virtuales:** `inserted` (filas nuevas: INSERT y UPDATE) y `deleted` (filas viejas: DELETE y UPDATE). Un UPDATE es un deleted más un inserted.
- Se dispara **una vez por sentencia**, no por fila: hay que pensar que inserted puede tener muchas filas (por eso se usa un JOIN o un cursor sobre inserted). Se dispara **aunque la sentencia afecte 0 filas**.
- **El evento y la acción forman una sola transacción** y se ejecutan de manera **atómica**: un `ROLLBACK` dentro del trigger deshace también la sentencia que lo disparó.
- `IF UPDATE(columna)` indica si la sentencia tocó esa columna.
- **Usos:** reglas de negocio que no se pueden expresar con constraints, **integridad referencial entre tablas de distintas bases de datos** (una FK no puede cruzar bases), auditoría, mantener tablas derivadas, impedir operaciones (por ejemplo, que no se borren registros de una tabla de auditoría).
- Los **triggers y las constraints** son las herramientas del RDBMS para controlar la integridad referencial.

**Constraint vs trigger:** el constraint es declarativo, más rápido y se valida antes de modificar; el trigger es procedural, más flexible (puede consultar otras tablas u otras bases) y más costoso. Regla: si alcanza con un constraint, usá un constraint.

#### Respuestas rápidas

- Para **ocultar columnas** de una tabla a una aplicación, el mejor objeto es una **vista**.
- Para que **no se borren registros de una tabla de auditoría**: un **trigger INSTEAD OF DELETE** que lo impida (o quitar el permiso DELETE).
- Para **autonumerar**: IDENTITY o SEQUENCE.
- Para **resultados intermedios** en un proceso largo: **tabla temporal**.
- Para **integridad entre dos bases**: **trigger**.

**Dos objetos para brindar seguridad:** una **vista** expone solo las filas y columnas autorizadas. Ejemplo: dar permiso SELECT a una vista de empleados que omite los sueldos. Un **stored procedure** expone una operación controlada con parámetros. Ejemplo: otorgar EXECUTE al procedimiento que registra un pago, con validación del importe, y reservar los permisos directos de escritura sobre la tabla al rol administrador (ver Desarrollo 13).

### Plantillas de T-SQL (SQL Server)

Para los ejercicios de guía y parcial, usá el [modelo de la cátedra](#modelo-de-la-cátedra). [Guía de T-SQL de la cursada](../06-fuentes-actualizacion/cursada/guia-tsql.pdf) · [Prácticos de parcial](../05-parciales/Parciales-TSQL-resueltos.sql)

```sql
-- Función escalar: se usa en un SELECT como dbo.fx_nombre(...)
CREATE FUNCTION dbo.fx_nombre (@p1 char(8), @p2 int)
RETURNS decimal(12,2)
AS
BEGIN
    DECLARE @r decimal(12,2);
    SELECT @r = SUM(x) FROM Tabla WHERE col = @p1;
    RETURN ISNULL(@r, 0);
END
GO

-- Función de tabla (inline): se usa en un FROM
CREATE FUNCTION dbo.fx_tabla (@p char(8)) RETURNS TABLE
AS RETURN (SELECT * FROM Tabla WHERE col = @p);
GO

-- Stored procedure con parámetro de salida
CREATE PROCEDURE dbo.sp_nombre (@entrada int, @salida int OUTPUT)
AS
BEGIN
    SET @salida = (SELECT COUNT(*) FROM Tabla WHERE col = @entrada);
END
GO
-- Llamada:  DECLARE @r int; EXEC dbo.sp_nombre 5, @r OUTPUT; SELECT @r;
```

#### Plantillas de triggers AFTER e INSTEAD OF

```sql
-- Trigger AFTER que valida y cancela (pensado para muchas filas)
CREATE TRIGGER tr_validar ON Tabla AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i WHERE /* condición inválida */ i.col < 0)
    BEGIN
        RAISERROR('Mensaje de error', 16, 1);
        ROLLBACK TRANSACTION;   -- deshace también la sentencia que lo disparó
    END
END
GO

-- Trigger INSTEAD OF: el trigger hace (o no) la operación
CREATE TRIGGER tr_en_lugar ON Tabla INSTEAD OF DELETE
AS
BEGIN
    DELETE t FROM Tabla t JOIN deleted d ON d.id = t.id
    WHERE /* solo las filas permitidas */ 1 = 1;
END
GO
```

#### Plantillas de cursor y manejo de errores

```sql
-- Cursor (solo si hay que procesar fila por fila)
DECLARE @cod char(8);
DECLARE c CURSOR FOR SELECT cod FROM Tabla;
OPEN c;
FETCH NEXT FROM c INTO @cod;
WHILE @@FETCH_STATUS = 0
BEGIN
    /* procesar @cod */
    FETCH NEXT FROM c INTO @cod;
END
CLOSE c;
DEALLOCATE c;

-- Transacción con manejo de errores
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE ...;
    UPDATE ...;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;   -- relanza el error
END CATCH
```

**Reglas que suman en el parcial:** los triggers deben funcionar para **varias filas a la vez** (JOIN con inserted o deleted, o un cursor). Una regla que debe valer "bajo cualquier circunstancia" y para "n aplicaciones" se implementa en el motor con **triggers** (o constraints). Las funciones no pueden modificar tablas: para modificar datos se usa un SP o un trigger. Una función recursiva sirve para jerarquías de profundidad desconocida (jefes y empleados, composición de productos), con un límite de 32 niveles de anidamiento.

### Práctica de objetos con finales

#### Tipos de triggers: opciones múltiples (15/12/2026)

**3.a. Consigna.** Marcá **todas** las afirmaciones correctas para los triggers de SQL Server. [Foto del final del 15/12/2026](../03-finales/recopilatorio/2026/final-2026-12-15.jpg)

- **I.** Se puede definir más de un `INSTEAD OF` y más de un `AFTER` para la misma tabla y el mismo evento.
- **II.** Un `INSTEAD OF` puede definirse sobre una vista.
- **III.** Un `INSTEAD OF` se puede definir únicamente sobre vistas.
- **IV.** Un trigger `AFTER UPDATE` y uno `INSTEAD OF UPDATE` pueden acceder a `inserted` y `deleted`.
- **V.** Hace falta un trigger distinto para `INSERT` y para `UPDATE`.

**Resolución.** Las correctas son **II y IV**. Para un mismo evento, la tabla puede tener varios `AFTER` y como máximo un `INSTEAD OF` (I es falsa). `INSTEAD OF` se admite en tablas y vistas (III es falsa). Un solo trigger puede declarar `AFTER INSERT, UPDATE` o `INSTEAD OF INSERT, UPDATE` (V es falsa). En un `UPDATE`, `deleted` contiene las filas anteriores e `inserted` las nuevas. [CREATE TRIGGER en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-trigger-transact-sql)

#### Usuarios e Ingresos: borrado en cascada (diciembre de 2026)

![Usuarios e Ingresos relacionados por idUsuario](diagramas/usuarios-ingresos.svg)

**3.b. Consigna.** Creá un trigger que borre los ingresos al eliminar un usuario mediante un DELETE.

**Resolución.**

```sql
-- Motor: SQL Server. Ejecutar CREATE TRIGGER en su propio lote.
CREATE TRIGGER dbo.TR_Usuarios_BorrarEnCascada
ON dbo.Usuarios
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DELETE i
    FROM dbo.Ingresos AS i
    JOIN deleted AS d ON d.idUsuario = i.idUsuario;

    DELETE u
    FROM dbo.Usuarios AS u
    JOIN deleted AS d ON d.idUsuario = u.idUsuario;
END;
```

**Trampa:** el trigger se dispara en Usuarios, donde se ejecuta el DELETE original. Borra primero las filas hijas para que la FK permita el borrado de los usuarios. El JOIN con deleted procesa todos los usuarios de la sentencia.

[Enunciado compartido en Telegram](../03-finales/recopilatorio/2026/final-2026-12-compartido-03.jpg) · [Sintaxis y ejecución de triggers en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-trigger-transact-sql)

#### Usuarios e Ingresos: DELETE que falla (25/09/2025)

Usá el diagrama del ejercicio de borrado en cascada.

**3.b. Consigna.** La sentencia `DELETE FROM Usuarios WHERE idUsuario = 8` da error. Explicá por qué puede fallar e implementá el objeto necesario para que se pueda borrar un usuario mediante ese DELETE.

[Enunciado de septiembre de 2025](../03-finales/recopilatorio/2025/final-2025-09-25.jpg)

**Resolución.** La FK impide borrar un usuario con ingresos. El trigger del [ejercicio de borrado en cascada](#usuarios-e-ingresos-borrado-en-cascada-diciembre-de-2026) borra las filas hijas antes de eliminar al usuario.

#### Carreras y Caballos: posición y cantidad de participantes (28/07/2026)

Cada fila de `Carreras` representa un participante. Usá `idCarrera` para identificar su carrera y `posicion` para el puesto asignado.

**3.b. Consigna.** Implementá la regla siguiente en la base. La posición de un caballo nunca puede superar la cantidad de participantes de su carrera.

**Resolución.**

```sql
-- Motor: SQL Server. Ejecutar CREATE TRIGGER en su propio lote.
CREATE TRIGGER dbo.TR_Carreras_ValidarPosicion
ON dbo.Carreras
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM dbo.Carreras AS r
        WHERE r.idCarrera IN (
            SELECT idCarrera FROM inserted
            UNION
            SELECT idCarrera FROM deleted
        )
        GROUP BY r.idCarrera
        HAVING MAX(r.posicion) > COUNT(*)
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'La posicion supera la cantidad de participantes.', 1;
    END;
END;
```

**Trampa:** validá con todas las filas de cada carrera afectada. Al borrar un participante, o moverlo a otra carrera, puede quedar una posición mayor al nuevo total en la carrera de origen. Por eso hacen falta deleted y el evento DELETE si la operación está permitida. COUNT(*) incluye a los participantes cuya posición todavía es NULL.

[Enunciado del 28/07/2026](../03-finales/recopilatorio/2026/final-2026-07-28.jpg)

#### Carreras y Caballos: puestos consecutivos (2019 y febrero de 2026)

![Carreras y Caballos relacionados por IdCarrera en el modelo de 2019](diagramas/carreras-caballos.svg)

Según el enunciado de 2019, hay como máximo un puesto 1 por carrera. Los participantes se insertan con Puesto en NULL y la mesa da por hecho que los registros de ambas tablas se conservan.

**3.b. Consigna.** Implementá la regla que exige que, para cada carrera, los puestos asignados sean consecutivos desde 1. Validá el estado de la carrera ante cambios hechos por cualquier aplicación. Un puesto NULL representa un caballo que todavía no tiene posición asignada. [Enunciado de 2019](../03-finales/recopilatorio/2019/2019-Final_25_de_Septiembre.pdf) · [Relato de febrero de 2026](../06-fuentes-actualizacion/telegram-extractos.md#10-de-febrero-de-2026--hashing-aislamiento-y-carreras)

**Resolución.** Adaptá el [trigger de posición y cantidad](#carreras-y-caballos-posición-y-cantidad-de-participantes-28072026) a **Caballos** para INSERT y UPDATE. Agrupá por `IdCarrera` en las carreras afectadas de inserted y deleted. Filtrá `Puesto IS NOT NULL` antes de agrupar. Rechazá la sentencia si algún grupo cumple `MIN(Puesto) <> 1 OR MAX(Puesto) <> COUNT(*) OR COUNT(DISTINCT Puesto) <> COUNT(*)`. Así detectás un mínimo inválido, huecos o puestos repetidos. Si todos los puestos son NULL, la carrera todavía no tiene posiciones asignadas.

#### Borrado de provincia en cascada (30/07/2024)

**3.a. Consigna.** Dado el siguiente modelo de datos, cree el/los objetos de base de datos necesarios para implementar la posibilidad de poder borrar una **Provincia** con un comando DELETE. En la hoja del examen decía "Ciudad", tachado y corregido a mano por "Provincia". [Foto del final](<../03-finales/recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) · [Corrección de la cátedra](<../03-finales/recopilatorio/2024/FINAL 30-07-24/resolucionCatedra.txt>)

![País se relaciona con Provincia por IDPAIS y Provincia con Ciudad por IDPCIA](diagramas/paises-provincias-ciudades.svg)

| Tabla | Columnas | Relación |
| --- | --- | --- |
| Pais | IDPAIS integer (PK), DETALLE varchar(20) | Un país tiene 0..N provincias |
| Provincia | IDPCIA integer (PK), IDPAIS integer (FK a Pais), HABITANTES integer | Una provincia tiene 0..N ciudades |
| Ciudad | IDCIUDAD integer (PK), IDPCIA integer (FK a Provincia), NOMBRE varchar(20) | Cada ciudad pertenece a una provincia |

**Resolución.** Un DELETE directo sobre una provincia con ciudades falla por la FK de Ciudad. Según la cátedra, había que interceptarlo con un trigger INSTEAD OF DELETE que borre primero las ciudades y después las provincias.

```sql
-- Motor: SQL Server
CREATE TRIGGER tr_borrar_provincia ON Provincia
INSTEAD OF DELETE
AS
BEGIN
    -- 1) las ciudades de TODAS las provincias que se quieren borrar
    DELETE FROM Ciudad
    WHERE IDPCIA IN (SELECT IDPCIA FROM deleted);

    -- 2) las provincias (este DELETE no vuelve a disparar el INSTEAD OF)
    DELETE FROM Provincia
    WHERE IDPCIA IN (SELECT IDPCIA FROM deleted);
END
```

- **Trigger, no stored procedure:** la consigna pide que funcione con un `DELETE` común sobre Provincia. Un SP obligaría a llamar a `EXEC` en lugar de DELETE.
- **Varias filas:** `IN (SELECT IDPCIA FROM deleted)` cubre un DELETE que borre muchas provincias a la vez. Usar una variable con un solo IDPCIA está mal.
- **Orden:** primero Ciudad y después Provincia, porque la FK impide borrar la provincia mientras tenga ciudades.
- **INSTEAD OF y no AFTER:** un AFTER DELETE nunca llega a ejecutarse, porque el DELETE de la provincia falla antes por la FK.

**Alternativa:** definir la FK de Ciudad con `ON DELETE CASCADE`. Es válida, pero cambia la estructura de la tabla; la cátedra pidió el trigger. El 3.b de este final está en [INSERT y clave primaria duplicada](#insert-y-clave-primaria-duplicada-30072024).

#### Borrado de provincia, laboratorios y otras reglas

**Consigna.** Para cada fila, abrí el enunciado para ver el modelo y escribí el trigger completo en SQL Server. Probalo con una sentencia que afecte varias filas y con un caso en el que la operación deba rechazarse.

| Final y modelo | Qué implementar | Resolución |
| --- | --- | --- |
| [30/07/2024](<../03-finales/recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) | Permitir eliminar una provincia con un DELETE. En el modelo, Ciudad referencia a Provincia | Ver [Borrado de provincia en cascada](#borrado-de-provincia-en-cascada-30072024) |
| [17/12/2024](<../03-finales/recopilatorio/2024/final 17-12-24.JPG>) | Una materia no puede estar el mismo día en laboratorios distintos (sin cambiar la estructura) | `AFTER INSERT, UPDATE` en Horario: si existe `Horario h JOIN inserted i ON h.materia_id = i.materia_id AND h.dia_id = i.dia_id AND h.labo_id <> i.labo_id`, entonces RAISERROR y ROLLBACK |
| [10/12/2024](<../03-finales/recopilatorio/2024/final 10-12-24.txt>) · [modelo de Persona](#persona-y-su-padre-abril-y-octubre-de-2024) | Impedir ciclos padre-hijo, incluidos los indirectos | `AFTER INSERT, UPDATE` en Persona y una función que sube por `su_padre_es` desde el padre nuevo. Si llega a la persona, hay ciclo: ROLLBACK |
| [23/07/2024](../03-finales/recopilatorio/2024/final-23-07-24.jpg) | Bloquear al usuario tras 3 logins fallidos en el día | Trigger en Login que cuenta los fallidos del día del usuario y actualiza su estado. Hay que considerar accesos concurrentes |

Hay código de referencia para [30/07](../03-finales/resueltos/Final-2024-07-30-resuelto.md), [17/12](../03-finales/resueltos/Final-2024-12-17-resuelto.md) y [10/12](../03-finales/resueltos/Final-2024-12-10-resuelto.md). **Esquema mental:** elegí una restricción declarativa si alcanza para la regla y la consigna lo permite. Si piden interceptar un DELETE común y borrar primero sus dependencias con un trigger, usá INSTEAD OF en la tabla padre. Diseñá el trigger para **varias filas** (JOIN con inserted o deleted).

### Verdadero o falso de objetos e integridad

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 32 | Un constraint CHECK siempre puede reemplazarse por un trigger. | **V.** El trigger puede validar cualquier condición (aunque es menos eficiente) |
| 33 | Un constraint es más eficiente que un trigger para validar el dominio de un atributo. | **V.** |
| 34 | Con triggers se puede simular la integridad referencial entre tablas de distintas bases de datos. | **V.** Una FK no puede cruzar bases; un trigger sí |
| 35 | El evento que dispara un trigger y su acción forman una transacción. | **V.** Un ROLLBACK en el trigger deshace también la sentencia |
| 36 | Un trigger no se ejecuta si la sentencia no afecta ninguna fila. | **F.** En SQL Server se dispara por sentencia, aunque afecte 0 filas |
| 37 | Se puede ejecutar un stored procedure dentro de un SELECT. | **F.** Se ejecuta con EXEC; en un SELECT se pueden usar funciones |
| 38 | Una vista ocupa espacio de almacenamiento con sus datos. | **F.** Es virtual: guarda solo la consulta (la vista materializada o snapshot sí guarda datos) |
| 39 | Una vista es un mecanismo de seguridad. | **V.** El usuario accede a la vista sin permisos sobre las tablas, y puede ver solo algunas columnas o filas |
| 40 | Una tabla temporal es visible para todas las sesiones. | **F.** La local (#) solo para la sesión que la creó; la global (##) sí es visible para todas |
| 41 | Un DBLink es bidireccional. | **F.** Es unidireccional; para ambos sentidos se necesitan dos |
| 43 | Consistencia e integridad son lo mismo. | **F.** Integridad son reglas que deben cumplir los datos; consistencia es pasar de datos válidos a datos válidos, vistos igual por todos |
| 46 | Una columna UNIQUE puede tener muchas filas con NULL (SQL Server). | **F.** En SQL Server admite un solo NULL |
| — | Un esquema no puede tener un propietario distinto del de la base de datos (15/12/2026) | **F.** SQL Server permite asignar otro usuario o rol de la base como propietario del esquema con `CREATE SCHEMA ... AUTHORIZATION`. [CREATE SCHEMA](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-schema-transact-sql) |
| — | En una tabla no se puede definir más de un trigger por evento (20/02/2024) | **F.** Puede haber varios AFTER por evento. Solo hay un **INSTEAD OF** por evento (22/12/2022) |
| — | Las funciones de usuario no permiten INSERT, DELETE ni UPDATE en su cuerpo (23/07/2024) | **V.** No pueden modificar tablas de la base, salvo variables de tabla locales |
| — | UNIQUE y PRIMARY KEY son lo mismo (2022–2023) | **F.** UNIQUE admite un NULL (en SQL Server) y puede haber varios por tabla; la PK es una sola y no admite NULL |

### Desarrollos de objetos e integridad

Escribí tu respuesta dentro del límite de la mesa. Comparala con el modelo.

#### Desarrollo 9. Todo sobre el objeto vista y su relación con la seguridad

Una vista es una tabla virtual definida por un SELECT sobre tablas u otras vistas, incluso de otra base. No ocupa espacio ni guarda datos: cada vez que se consulta ejecuta la consulta, así que es dinámica. Sirve para ocultar la complejidad del modelo, personalizar la percepción de cada usuario, mantener compatibilidad con un esquema viejo y, sobre todo, como mecanismo de seguridad: se le da al usuario permiso sobre la vista y no sobre las tablas, y la vista expone solo ciertas columnas (oculta, por ejemplo, el sueldo) o ciertas filas (las de su sucursal). Con WITH CHECK OPTION impide insertar o modificar filas que queden fuera de su filtro, lo que también la hace útil para la integridad. Se diferencia del snapshot o vista materializada, que sí guarda el resultado y se actualiza con un refresh.

#### Desarrollo 10. Constraints, triggers e integridad

La integridad son las reglas que deben cumplir los datos: de entidad (PK única y no nula), referencial (toda FK existe como PK o es nula) y semántica (dominio y reglas de negocio). La primera herramienta son los constraints (PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, DEFAULT, NOT NULL): son declarativos, solo sirven para la integridad y son los más eficientes. Cuando la regla excede lo que expresa un constraint (consultar otras tablas, reglas entre bases de datos, lógica de negocio compleja), se usan triggers: código que se dispara ante INSERT, UPDATE o DELETE, forma una transacción con la sentencia y puede cancelarla con ROLLBACK. Un CHECK siempre puede reemplazarse por un trigger, pero no al revés. En tercer lugar se pueden usar SP, funciones y vistas con CHECK OPTION.

#### Desarrollo 13. Mencione dos objetos de base de datos que pueden brindar seguridad y explique cómo los usaría

*(02/12/2025, 28/07/2026 y mesa compartida el 03/12/2026)* Una **vista** permite exponer un subconjunto de filas y columnas. Por ejemplo, se otorga SELECT sobre una vista con nombre y sector de los empleados que omite su sueldo. Los permisos directos sobre la tabla quedan reservados a los roles autorizados. Un **stored procedure** permite habilitar una operación concreta con EXECUTE y aplicar sus validaciones en la base. Por ejemplo, el rol de caja ejecuta el procedimiento de registro de pagos, que controla el importe y deja un registro de auditoría. El rol trabaja a través del procedimiento y los permisos directos sobre las tablas se administran por separado.

### Ejercicios de T-SQL de guía y parcial

#### T-SQL 1. Guía 1: estado de un depósito para un artículo (función escalar)

**Consigna.** Creá una función escalar que reciba los códigos de un producto y un depósito. A partir del stock actual y el máximo, devolvé «DEPOSITO COMPLETO» si llegó al límite y, en caso contrario, «OCUPACION DEL DEPOSITO X %», con X igual al porcentaje ocupado. En esta solución, un máximo desconocido o igual a cero se trata como depósito completo.

**Resolución.**

```sql
CREATE FUNCTION dbo.fx_ocupacion (@producto char(8), @deposito char(2))
RETURNS varchar(50)
AS
BEGIN
    DECLARE @stock decimal(12,2), @limite decimal(12,2);
    SELECT @stock = stoc_cantidad, @limite = stoc_stock_maximo
    FROM STOCK
    WHERE stoc_producto = @producto AND stoc_deposito = @deposito;

    IF @limite IS NULL OR @limite = 0 OR @stock >= @limite
        RETURN 'DEPOSITO COMPLETO';
    RETURN 'OCUPACION DEL DEPOSITO ' + CAST(CAST(@stock * 100 / @limite AS int) AS varchar) + ' %';
END
```

#### T-SQL 2. Guía 3: un único gerente general (SP con OUTPUT)

**Consigna.** Creá un procedimiento que deje un solo empleado sin jefe y devuelva por parámetro OUTPUT cuántos empleados estaban inicialmente sin jefe. Si hay varios candidatos, elegí al de mayor salario y desempatá por mayor antigüedad. Asignalo como jefe directo del resto de los candidatos.

**Resolución.**

```sql
CREATE PROCEDURE dbo.sp_unico_gerente (@sin_jefe int OUTPUT)
AS
BEGIN
    SELECT @sin_jefe = COUNT(*) FROM Empleado WHERE empl_jefe IS NULL;

    IF @sin_jefe > 1
    BEGIN
        DECLARE @gerente numeric(6,0);
        SELECT TOP 1 @gerente = empl_codigo
        FROM Empleado
        WHERE empl_jefe IS NULL
        ORDER BY empl_salario DESC, empl_ingreso ASC;   -- mayor antigüedad = ingreso más viejo

        UPDATE Empleado SET empl_jefe = @gerente
        WHERE empl_jefe IS NULL AND empl_codigo <> @gerente;
    END
END
```

#### T-SQL 3. Guía 11: empleados a cargo, directos e indirectos (función recursiva)

**Consigna.** Creá el objeto que, dado el código de un empleado, cuente cuántos empleados están a su cargo directa o indirectamente. Contá a cada subordinado solo si su código es mayor que el de su propio jefe directo. Suponé que la jerarquía es acíclica.

**Resolución.**

```sql
CREATE FUNCTION dbo.fx_a_cargo (@jefe numeric(6,0))
RETURNS int
AS
BEGIN
    RETURN ISNULL((
        SELECT SUM(CASE WHEN e.empl_codigo > @jefe THEN 1 ELSE 0 END
                   + dbo.fx_a_cargo(e.empl_codigo))
        FROM Empleado e
        WHERE e.empl_jefe = @jefe
    ), 0);
END
```

**Trampa.** Recorré también los descendientes de un empleado que quedó fuera del conteo. Cualquiera de ellos puede cumplir la condición con respecto a su propio jefe directo.

#### T-SQL 4. Guía 10: borrar un artículo solo si no tiene stock (INSTEAD OF DELETE)

**Consigna.** Interceptá el DELETE en Producto. Si alguno de los artículos solicitados tiene stock positivo en algún depósito, cancelá la operación completa y emití un mensaje de error. Si ninguno tiene stock, borrá primero sus filas de STOCK y después el producto. El DELETE puede afectar varias filas.

**Resolución.**

```sql
CREATE TRIGGER tr_borrar_producto ON Producto INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM deleted d
               JOIN STOCK s ON s.stoc_producto = d.prod_codigo
               WHERE s.stoc_cantidad > 0)
    BEGIN
        RAISERROR('Hay artículos con stock: no se borra ninguno', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Si llegó acá, ninguno tiene stock positivo
    DELETE s FROM STOCK s JOIN deleted d ON d.prod_codigo = s.stoc_producto;
    DELETE p FROM Producto p JOIN deleted d ON d.prod_codigo = p.prod_codigo;
END
```

**Por qué no hace falta filtrar en los DELETE:** el IF corta con ROLLBACK y RETURN, así que después del IF ningún producto de `deleted` tiene stock positivo. Se borran primero las filas de STOCK porque la FK impide borrar antes el producto. Funciona para un DELETE de muchas filas, sin cursor y sin deshabilitar la FK.

#### T-SQL 5. Guía 12: un producto nunca puede estar compuesto por sí mismo (niveles desconocidos)

**Consigna.** Impedí que un producto esté compuesto por sí mismo directa o indirectamente. Puede haber cualquier cantidad de niveles y varias aplicaciones pueden escribir en Composicion. Controlá tanto las altas como los cambios y partí de una composición válida.

**Resolución.**

```sql
-- ¿@buscado aparece en el árbol de composición de @producto?
CREATE FUNCTION dbo.fx_contiene (@producto char(8), @buscado char(8))
RETURNS bit
AS
BEGIN
    IF @producto = @buscado RETURN 1;
    IF EXISTS (SELECT 1 FROM Composicion
               WHERE comp_producto = @producto
                 AND dbo.fx_contiene(comp_componente, @buscado) = 1)
        RETURN 1;
    RETURN 0;
END
GO

CREATE TRIGGER tr_composicion ON Composicion AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i
               WHERE dbo.fx_contiene(i.comp_componente, i.comp_producto) = 1)
    BEGIN
        RAISERROR('Un producto no puede componerse a sí mismo', 16, 1);
        ROLLBACK TRANSACTION;
    END
END
```

**Por qué así:** "no se conoce la cantidad de niveles" obliga a la recursión: el producto A tampoco puede estar dentro de un componente de un componente de A. La solución original solo miraba el nivel directo y solo el INSERT. "Accedida por n aplicaciones" obliga a un trigger.

#### T-SQL 6. Parcial 19/11/2022: precio distinto al de PRODUCTO, con registro de errores

**Consigna.** Al insertar ítems de factura, compará el precio entrante con el del producto. Registrá cada diferencia con los datos del ítem y los dos precios en Error_Precio_Item, suponiendo que la tabla de registro existe. Para esta variante, guardá el ítem con el precio de Producto.

**Resolución.**

```sql
CREATE TRIGGER tr_precio_item ON Item_Factura INSTEAD OF INSERT
AS
BEGIN
    -- 1) registrar los intentos con precio distinto
    INSERT INTO Error_Precio_Item (err_tipo, err_sucursal, err_numero, err_producto,
                                   err_cantidad, err_precio_erroneo, err_precio_correcto)
    SELECT i.item_tipo, i.item_sucursal, i.item_numero, i.item_producto,
           i.item_cantidad, i.item_precio, p.prod_precio
    FROM inserted i JOIN Producto p ON p.prod_codigo = i.item_producto
    WHERE i.item_precio <> p.prod_precio;

    -- 2) grabar todos los ítems con el precio de PRODUCTO
    INSERT INTO Item_Factura (item_tipo, item_sucursal, item_numero, item_producto,
                              item_cantidad, item_precio)
    SELECT i.item_tipo, i.item_sucursal, i.item_numero, i.item_producto,
           i.item_cantidad, p.prod_precio
    FROM inserted i JOIN Producto p ON p.prod_codigo = i.item_producto;
END
```

Si la consigna pide **rechazar** (en lugar de corregir) los ítems con precio distinto, en el paso 2 se insertan solo los que tienen `i.item_precio = p.prod_precio`.

#### T-SQL 7. Parcial: integridad referencial de fact\_vendedor sin FK

**Consigna.** Sin definir una FK, garantizá que todo fact_vendedor informado corresponda a un empleado. Controlá tanto los cambios en Factura como el borrado o cambio de código de un empleado referenciado.

**Resolución.**

```sql
CREATE TRIGGER tr_factura_vendedor ON Factura AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i
               WHERE i.fact_vendedor IS NOT NULL
                 AND NOT EXISTS (SELECT 1 FROM Empleado e WHERE e.empl_codigo = i.fact_vendedor))
    BEGIN
        RAISERROR('El vendedor no existe', 16, 1);
        ROLLBACK TRANSACTION;
    END
END
GO

CREATE TRIGGER tr_empleado_facturas ON Empleado AFTER DELETE, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM deleted d
               JOIN Factura f ON f.fact_vendedor = d.empl_codigo
               WHERE NOT EXISTS (SELECT 1 FROM Empleado e WHERE e.empl_codigo = d.empl_codigo))
    BEGIN
        RAISERROR('El empleado tiene facturas asociadas', 16, 1);
        ROLLBACK TRANSACTION;
    END
END
```

**Error de la solución original:** solo controlaba Factura. Si se borra un empleado, la factura queda apuntando a un vendedor inexistente.

#### T-SQL 8. Parcial 1/7/2023: tabla PRODUCTOS\_VENDIDOS siempre consistente

**Consigna.** Creá y cargá PRODUCTOS_VENDIDOS con una fila por producto y período YYYYMM, con el precio máximo de venta y la suma de unidades. Mantenela actualizada ante INSERT, UPDATE y DELETE en Item_Factura.

**Resolución.**

```sql
CREATE TABLE PRODUCTOS_VENDIDOS (
    prodv_periodo char(6), prodv_producto char(8),
    prodv_precio_max decimal(12,2), prodv_unidades decimal(12,2),
    PRIMARY KEY (prodv_periodo, prodv_producto));
GO

CREATE TRIGGER tr_productos_vendidos ON Item_Factura AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    -- períodos y productos tocados por la sentencia (filas nuevas y viejas)
    DECLARE @af TABLE (periodo char(6), producto char(8));
    INSERT INTO @af
    SELECT DISTINCT CONVERT(char(6), f.fact_fecha, 112), x.item_producto
    FROM (SELECT item_tipo, item_sucursal, item_numero, item_producto FROM inserted
          UNION
          SELECT item_tipo, item_sucursal, item_numero, item_producto FROM deleted) x
    JOIN Factura f ON f.fact_tipo = x.item_tipo AND f.fact_sucursal = x.item_sucursal
                  AND f.fact_numero = x.item_numero;

    -- se borran y se recalculan desde cero (así el máximo baja si se borra la venta más cara)
    DELETE pv FROM PRODUCTOS_VENDIDOS pv
    JOIN @af a ON a.periodo = pv.prodv_periodo AND a.producto = pv.prodv_producto;

    INSERT INTO PRODUCTOS_VENDIDOS
    SELECT a.periodo, a.producto, MAX(i.item_precio), SUM(i.item_cantidad)
    FROM @af a
    JOIN Item_Factura i ON i.item_producto = a.producto
    JOIN Factura f ON f.fact_tipo = i.item_tipo AND f.fact_sucursal = i.item_sucursal
                  AND f.fact_numero = i.item_numero
                  AND CONVERT(char(6), f.fact_fecha, 112) = a.periodo
    GROUP BY a.periodo, a.producto;
END
```

**Carga inicial.** Ejecutá una vez sobre la tabla nueva vacía, durante la instalación del trigger y sin cambios simultáneos en las tablas de origen.

```sql
INSERT INTO PRODUCTOS_VENDIDOS (prodv_periodo, prodv_producto, prodv_precio_max, prodv_unidades)
SELECT CONVERT(char(6), f.fact_fecha, 112), i.item_producto,
       MAX(i.item_precio), SUM(i.item_cantidad)
FROM Item_Factura i
JOIN Factura f ON f.fact_tipo = i.item_tipo AND f.fact_sucursal = i.item_sucursal
              AND f.fact_numero = i.item_numero
GROUP BY CONVERT(char(6), f.fact_fecha, 112), i.item_producto;
```

**Trampa.** Conservá los ceros del mes, contemplá el DELETE y en un UPDATE recalculá tanto el grupo anterior como el nuevo.

## 4. Índices, hashing y árboles B

En un ABB la estructura de búsqueda y los datos son lo mismo. En acceso a datos se separan: por un lado los **datos originales** (la tabla, en disco) y por otro una **estructura aparte** que guarda **claves** y **punteros** (la dirección donde empieza el registro) para llegar más rápido.

### Índices

Un **índice** es una estructura en disco o en memoria, asociada a una tabla o vista, que **acelera la búsqueda** de filas manteniendo las claves ordenadas. Suele implementarse con un **árbol B+**. Es **independiente física y lógicamente** de los datos y es opcional.

- **Costo:** cada INSERT, UPDATE o DELETE obliga a actualizar la tabla **y** sus índices. Deben existir "en su justa medida".
- **Cuándo prescindir de uno:** cuando no hay búsquedas frecuentes por esa columna, en tablas chicas o en columnas con muy pocos valores distintos.
- **Selectividad:** un filtro selectivo recupera una fracción pequeña de las filas. El optimizador estima costos con estadísticas, cantidad de filas esperadas y columnas necesarias. Puede elegir un scan si espera leer gran parte de la tabla.
- **Índice único:** además de dar acceso rápido, hace cumplir la unicidad. En SQL Server, la PK se respalda con un índice único.

**Tipos de acceso**

- **Secuencial:** en el orden en que se ingresaron los datos.
- **Secuencial indexado:** en el orden de una clave definida (vía índice).
- **Directo o random:** se va directo a una clave, sin recorrido previo (hashing).

### Hashing

Una **función de hash** transforma una clave en una **posición** de una tabla (acceso directo). Propiedades: **determinística** (misma entrada, misma salida), **rápida** y con **buena dispersión** (que reparta las claves en toda la tabla). **No tiene inversa**: de la posición no se recupera la clave (**Verdadero** en el V/F). Hashing significa dispersión.

**Tamaño de la tabla:** el primer número primo (o el segundo o tercero, para más dispersión) mayor que la cantidad de claves. Con 300 claves: **307** posiciones (0 a 306).

**Funciones de hash** (no resuelven colisiones, solo calculan la posición):

- **Dobles:** se parte la clave en dos, se pasan a binario, se hace **suma or exclusivo** (XOR: 1 si los bits son distintos) y se pasa a decimal; si se sale de rango, mod(tamaño). Ejemplo, clave 2967: 29 = 0011101, 67 = 1000011, XOR = 1011110 = **94**.
- **Cuadrado medio:** se eleva la clave al cuadrado y se toman los k dígitos del medio (k = dígitos del tamaño de la tabla); si se sale de rango, mod(tamaño). Ejemplo, clave 2869: 2869² = 82**311**61, 311 > 306, así que 311 mod 307 = **4**.
- **Módulo o división:** clave mod tamaño de la tabla.

**Colisión:** dos claves distintas dan la misma posición (hash(i) = hash(j) = n). Por ejemplo, 2869 y 2 dan 4.

### Hashing estático (abierto) y dinámico (chaining)

|  | Hashing estático o abierto | Hashing dinámico o chaining |
| --- | --- | --- |
| Estructura de la tabla | Clave, puntero, **bit de baja lógica** | Clave, puntero, **link a lista** de claves que colisionaron |
| Ante una colisión | Función de **re-hash**, que recibe la **posición** (no la clave) y devuelve otra, las veces que haga falta | Se agrega un nodo a la **lista** de esa posición |
| Bajas | Todas **lógicas** (borrar físicamente cortaría la cadena de re-hash y la clave siguiente "no existiría") | Todas **físicas** |
| Lecturas en el peor caso | Cantidad de re-hash + 1 | n + 1 (n = nodos de la lista) |
| Uso |  | Es el que usan los motores de BD |

- **Re-hash correcto:** debe recorrer **todas** las posiciones antes de volver a la inicial; si vuelve antes, hay posiciones que nunca devuelve y puede decir "tabla llena" sin estarlo. Fórmula: **mod(tamaño)(posición + primo)**.
- **Clustering:** si el primo sumado es 1, se forman bloques de posiciones ocupadas contiguas y cada colisión recorre todo el bloque. Se evita usando un **primo relativamente grande** (13, 17…).
- Otra clasificación, según la segunda fuente: **estático = tamaño de tabla fijo** (simple si se conoce el volumen; si se llena hay que redimensionar, lo cual es costoso); **dinámico = la tabla crece o se achica** (rehashing con cambio de tamaño, *extensible hashing*, *linear hashing*); es más flexible y eficiente en memoria.

**Técnicas de manejo de colisiones**

- **Encadenamiento (chaining):** cada casilla apunta a una lista con los registros que colisionan. Facilita altas y bajas; usa más memoria y se degrada si las listas son largas.
- **Direccionamiento abierto:** todo queda dentro de la tabla; se busca otra posición por **sondeo lineal** (la siguiente, en forma circular), **sondeo cuadrático** (a distancia i²) o **doble hashing** (una segunda función de hash da el salto). No usa estructuras extra, pero empeora con la tabla muy ocupada.
- **Cubos (buckets):** cada posición apunta a un cubo con varios elementos; si se llena, se desborda en cubos encadenados (*bucket chaining*) o en un área separada (*separate overflow*).

**Hashing en índices:** `WHERE id = 40` se resuelve calculando el hash y revisando las coincidencias de esa posición. Para `WHERE id BETWEEN 40 AND 4000`, las claves vecinas pueden caer en posiciones alejadas. Un índice hash no permite recorrer el rango en orden. Con muchas claves duplicadas o colisiones, aumenta el trabajo de cada búsqueda.

### Árbol B y B+

**Árbol m-ario:** grado mayor que 2. Una tabla grande no entra en RAM, así que el índice se arma con un árbol de grado alto (de 50 a 2000, según el tamaño de la clave y de la página de disco).

**Árbol B:** árbol m-ario (de **orden m**, no binario) para crear **índices físicos**. Es **independiente física y lógicamente** de la tabla. Objetivo: **minimizar las E/S a disco**. Está **balanceado: todas las hojas están en el mismo nivel**, y por eso búsqueda, inserción y baja son **O(log n)**. Sirve para grandes volúmenes (lo usan los sistemas operativos para directorios y los motores para índices).

- **Nodo raíz o rama:** claves ordenadas y punteros a nodos con claves **menores o iguales**.
- **Nodo hoja:** claves ordenadas y la **posición relativa de los datos** (rowId).

**Operaciones**

- **Búsqueda:** como en un ABB, pero en cada nodo se decide entre tantos caminos como hijos tenga.
- **Inserción:** se busca desde la raíz y se inserta en la hoja donde terminó la búsqueda.
- **Split:** si la hoja está llena, se divide en dos (la mitad menor y la mitad mayor) y se actualiza el padre; si el padre también se llena, se divide él (y puede crecer una nueva raíz).
- **Eliminación:** se busca la clave y se borra de su hoja (si no está, no existe).
- **Fusión:** al borrar, un nodo puede quedar por debajo de la ocupación mínima. Si un hermano puede ceder una clave, se redistribuye. Si no puede, se fusionan los nodos y se actualiza el padre. El ajuste puede propagarse y reducir la altura si la raíz se queda con un único hijo.

**Ejemplo (grado 3, el padre guarda la clave mayor de cada hijo):** se insertan 22, 3, 5, 11, 23, 54, 10, 14.

1. 22, 3, 5 → hoja \[3, 5, 22\].
2. 11 → no entra: split en \[3, 5\] y \[11, 22\]; nace la raíz \[5, 22\].
3. 23 → \[11, 22, 23\]; la raíz pasa a \[5, 23\].
4. 54 → split en \[11, 22\] y \[23, 54\]; raíz \[5, 22, 54\].
5. 10 → \[10, 11, 22\].
6. 14 → split en \[10, 11\] y \[14, 22\]; la raíz tendría 4 hijos, así que también se divide: \[5, 11\] y \[22, 54\], con nueva raíz \[11, 54\].

**Árbol B+:** los nodos internos guían la búsqueda y las **hojas enlazadas** contienen las entradas que llevan a los registros. Para un **rango**, se baja hasta la primera clave y se recorren las hojas en orden. El índice puede evitar un ordenamiento adicional si su orden coincide con el `ORDER BY`. En la definición clásica de **árbol B**, una clave con su referencia también puede encontrarse en un nodo interno. El ejemplo anterior usa el esquema de la cursada, con referencias a los registros en las hojas. Si te preguntan cuántos niveles se leen, identificá qué esquema usa el enunciado.

### Hashing vs árbol B (pregunta de final)

| Criterio | Hashing | Árbol B / B+ |
| --- | --- | --- |
| Tipo de acceso | Directo: aplicar la función y leer | Recorrido desde la raíz: O(log n) lecturas |
| Búsqueda por valor puntual (=) | **El más rápido** (1 lectura si no hay colisiones) | Bueno (pocas lecturas por el grado alto) |
| Búsqueda por rango, BETWEEN, ORDER BY | Las posiciones hash carecen de orden por clave | B+: hojas enlazadas y ordenadas |
| Claves duplicadas | Pensado para claves únicas; rinde mal con duplicadas | Las admite |
| Mantenimiento | Colisiones, re-hash, bajas lógicas (estático); tamaño de tabla a definir | Split y fusión automáticos; siempre balanceado |
| Orden de los datos | Los dispersa: no hay orden | Mantiene las claves ordenadas |
| Uso en motores | Índices hash para igualdad | Tipo de índice más usado (por defecto) |

**Cuándo conviene hashing:** claves **únicas**, consultas **por igualdad** (por ejemplo, búsqueda por PK o por código), volumen conocido y sin necesidad de rangos ni de orden. En todo lo demás, árbol B+.

**V/F de parcial:** "el árbol B es más performante que el B+ para claves puntuales": **Falso**. "El árbol B es más performante para rangos que el B+": **Falso**. "El B+ permite búsquedas por rango con claves duplicadas": **Verdadero**. "En un árbol B todas las hojas están en el mismo nivel": **Verdadero**. "El método de dobles o el de cuadrado medio resuelven colisiones": **Falso**, son funciones de hash. "Al producirse una colisión en direccionamiento abierto se agrega un nodo a una lista": **Falso**, eso es chaining; en direccionamiento abierto se aplica re-hash.

### Índices y performance (17/12/2024)

**Consigna de repaso.** Explicá por qué una clave corta puede acelerar el acceso por índice y en qué condiciones el índice perjudica el rendimiento. Agregá qué buscarías en el plan de ejecución para verificarlo.

**Resolución.**

- **Una clave numérica corta es más rápida que una compuesta o un string largo:** la comparación es más barata, entran más claves por página (el árbol tiene mayor grado y menos niveles, y hay menos E/S) y el índice ocupa menos y queda en caché.
- **Un índice perjudica cuando** la tabla tiene muchas escrituras y pocas lecturas por esa columna, cuando hay demasiados índices, cuando la columna tiene baja selectividad (pocos valores distintos), cuando la tabla es chica o cuando las consultas no lo pueden usar (`LIKE '%x'`, funciones sobre la columna).
- **Qué columnas indexar (05/12/2023):** las del WHERE y las de los JOIN que tengan buena selectividad. No conviene indexar columnas con pocos valores distintos ni las que se filtran con `LIKE '%…'`.
- **Plan de ejecución:** muestra cómo resuelve la consulta el optimizador (seek o scan, tipo de join, costos). Sirve para detectar y corregir problemas de performance.

### Verdadero o falso de acceso a datos

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 22 | El método de dobles (o el de cuadrado medio) resuelve las colisiones de hashing. | **F.** Son funciones de hash; las colisiones se resuelven con re-hash, chaining o cubos |
| 23 | No existe función inversa del hash. | **V.** Desde la posición no se recupera la clave |
| 24 | En direccionamiento abierto, ante una colisión se agrega un nodo a la lista de esa posición. | **F.** Eso es chaining (dinámico); en direccionamiento abierto se aplica re-hash hasta una posición libre |
| 25 | En hashing estático las bajas son físicas. | **F.** Son lógicas: borrar físicamente cortaría la cadena de re-hash |
| 26 | Hashing es eficiente para búsquedas por rango. | **F.** Busca valor por valor; es peor que un full scan |
| 27 | El árbol B es más performante que el B+ para búsquedas por rango. | **F.** El B+ enlaza las hojas y recorre el rango hacia el costado |
| 28 | El árbol B es más performante que el B+ para claves puntuales. | **F.** (respuesta de la cátedra) |
| 29 | El árbol B+ permite búsquedas por rango con claves duplicadas. | **V.** |
| 30 | En un árbol B todas las hojas están en el mismo nivel. | **V.** Está balanceado por construcción (split y fusión) |
| 31 | Los índices sirven para garantizar la integridad. | **F.** Solo aceleran el acceso; la integridad se logra con constraints y triggers |
| — | Las funciones de hash provocan colisiones (28/07/2026) | **V.** Claves distintas pueden caer en la misma posición |

### Desarrollos de acceso a datos

Escribí tu respuesta dentro del límite de la mesa. Comparala con el modelo.

#### Desarrollo 1. Compare hashing y árbol B como métodos de acceso a datos

*(final julio 2022)* Ambos son estructuras independientes de la tabla que guardan claves y punteros a los registros. Hashing aplica una función a la clave y obtiene directamente la posición: es acceso directo y, sin colisiones, resuelve una búsqueda por igualdad con una sola lectura. Sus problemas son las colisiones (que obligan a re-hash, listas o cubos), el tamaño de la tabla, que hay que dimensionar (un primo mayor a la cantidad de claves), las bajas lógicas en el hashing estático y que no conserva orden: no sirve para rangos ni para ORDER BY y rinde mal con claves duplicadas. El árbol B es un árbol m-ario balanceado (todas las hojas en el mismo nivel) que minimiza las E/S a disco: búsqueda, alta y baja son O(log n), con pocas lecturas por su grado alto. Se reorganiza solo (split y fusión), admite claves duplicadas y mantiene las claves ordenadas; su variante B+ enlaza las hojas y resuelve rangos y ORDER BY. Conclusión: hashing es mejor para accesos puntuales por clave única; el árbol B o B+ es el más general y el que usan los motores por defecto.

#### Desarrollo 2. ¿En qué casos hashing sería mejor que árbol B para crear índices?

*(final marzo 2022)* Cuando las consultas son por igualdad sobre una clave única (por ejemplo `WHERE id = 40` o la búsqueda de un cliente por su código), porque la función de hash lleva directo a la posición con una lectura (n + 1 en el peor caso con chaining), mientras el árbol B recorre de la raíz a la hoja (log n lecturas). Conviene si la cantidad de claves es conocida y estable (para dimensionar la tabla y evitar colisiones), si la función dispersa bien y si no se necesitan rangos (BETWEEN, mayor o menor), ordenamientos ni claves muy repetidas, que son los casos en los que el árbol B+ es superior.

#### Desarrollo 14. Explique el árbol B como acceso a datos, con split y fusión

*(15/07/2025, 24/02/2026 y mesa compartida el 03/12/2026)* El árbol B es un índice de múltiples ramas con hojas al mismo nivel. Cada nodo agrupa claves ordenadas en una página. La búsqueda compara en esa página y elige el hijo que cubre el intervalo de la clave. El alto grado reduce la altura y, por lo tanto, las lecturas de disco. Una inserción que desborda un nodo provoca un **split**: se divide el contenido y se actualiza el padre. Al borrar, si falta ocupación se puede redistribuir con un hermano o **fusionar** los nodos si el hermano no puede ceder una clave. Ambos ajustes pueden propagarse hacia la raíz. En B+, las hojas enlazadas permiten recorrer rangos en orden.

#### Desarrollo 17. ¿Cuándo conviene crear un índice y para qué sirve el plan de ejecución?

*(24/02/2026 y 03/03/2026)* Conviene cuando una consulta frecuente filtra por una clave selectiva, une tablas por esa columna o aprovecha su orden. Ejemplo: un índice por código de cliente ayuda a buscar unas pocas facturas en una tabla grande. En una tabla pequeña o con muchas escrituras, el costo de mantener el índice puede superar su beneficio. El plan muestra cómo ejecuta el motor la consulta, por ejemplo si hace un seek o scan, cómo une las tablas y dónde ordena. Sirve para evaluar si el índice o una reescritura realmente mejora el acceso.

## 5. Grafos

Un grafo G = (V, A) modela un problema: los **vértices** son los elementos y las **aristas** las relaciones entre ellos. Es un **modelo abstracto**: tiene definición pero no existe físicamente. Para almacenarlo hay que representarlo en una estructura computacional.

- **Nodo simple:** guarda un único valor. **Nodo compuesto:** guarda un conjunto de valores (una estructura).
- **Grado de un nodo:** cantidad de aristas que lo afectan. En los dirigidos: **grado positivo** = aristas que salen; **grado negativo** = aristas que llegan.
- **Camino:** vinculación directa o indirecta entre dos nodos, sin importar el sentido de las aristas.
- **Paso:** camino que respeta el sentido de las aristas. Solo tiene sentido en grafos dirigidos; en los no dirigidos paso = camino.
- **Ciclo:** paso o camino con origen = destino. Puede tener uno o más arcos (un **bucle** es un ciclo de un arco).

### Clasificación

| Criterio | Tipo | Definición |
| --- | --- | --- |
| Dirección | Dirigido | Las aristas tienen sentido |
|  | No dirigido | Las aristas no tienen sentido |
| Restricciones de la relación | Restricto | La relación **no** es reflexiva (sin bucles), **no** es simétrica (sin ciclos simples) y **no** es transitiva |
|  | Equivalente | La relación **es** reflexiva, simétrica y transitiva |
|  | Irrestricto | Sin ninguna restricción. Es el más difícil de administrar porque aparecen ciclos |

**Ejemplos de grafo irrestricto** (pregunta de final): una **red de rutas o calles** entre ciudades (hay doble mano, ciclos, varias rutas entre dos puntos y caminos que vuelven al origen); una **red social** (amistades mutuas, ciclos de seguidores); una **red de computadoras o de transporte**; el **flujo de estados de un trámite** que puede volver a estados anteriores.

### Caracterización

| Grafo | Característica |
| --- | --- |
| Libre | No tiene aristas (A = ∅); todos los vértices están aislados |
| Completo | Tiene todas las aristas posibles: cada vértice se conecta con todos (incluido él mismo) |
| Regular | Todos los vértices tienen el mismo grado |
| Simple | Entre dos vértices hay como máximo una arista |
| Complejo | Puede haber más de una arista entre dos vértices (todo grafo no simple) |
| Conexo | Entre todo par de vértices hay un camino (directo o indirecto) |
| No conexo | Hay un grupo de vértices desconectado del resto |
| Complementario (Gᶜ) | Mismos vértices que G; sus aristas son las que le faltan a G para ser completo |

### Representación computacional

**Estática:** espacio fijo que contempla todas las relaciones posibles, existan o no. Usa vectores y matrices.

- **Matriz de adyacencia:** cuadrada; fila = nodo origen, columna = nodo destino; cada celda indica cuántas aristas van de origen a destino (0 = ninguna, 1 = una, 2 en un bucle). Si el grafo es dirigido, la matriz no es simétrica.
- **Matriz de incidencia:** filas = nodos, columnas = aristas. Se pone 1 en el nodo origen de la arista, 2 en el nodo destino y 3 si es un bucle (0 si el nodo no participa).
- **Limitación:** no se pueden guardar atributos de las relaciones.

**Dinámica:** el espacio crece y decrece con el grafo. Usa punteros. Espacio = vértices + aristas + punteros.

| Representación | Estructura | Limitación o ventaja |
| --- | --- | --- |
| Lista de adyacencia | Lista de **nodos vértice** (idNodo, atributos, next\*, puntero a sublista de aristas). Cada vértice tiene una sublista de **nodos arista** con los arcos que **salen** de él (idArco, atributos de la relación, next\*, puntero al vértice destino) | Guarda atributos de vértices y aristas |
| Dinámica con grado fijo | Si el grado es fijo, un único tipo de nodo: atributos, next\* y **n punteros** (n = grado) en lugar de la sublista | **No guarda atributos de las aristas** |
| Pfaltz | Ampliación de la lista de adyacencia. El nodo vértice tiene puntero a la lista de arcos **salientes** y a la de arcos **entrantes**. El nodo arco tiene atributos, puntero al próximo saliente, al próximo entrante, al nodo origen y al nodo destino. Los arcos **no se duplican** | Permite recorrer en ambos sentidos |

| Criterio | Estática | Dinámica |
| --- | --- | --- |
| Espacio | Fijo; desperdicia en grafos con pocas aristas | Variable; los punteros desperdician en grafos con muchas aristas. No siempre ocupa menos |
| Velocidad | Más rápida (acceso directo) | Más lenta (hay que saltar de nodo en nodo) |
| Cuándo usarla | Grafos **pequeños** o **densos** | Grafos **grandes**, **dispersos** o que **cambian mucho** |

**Preguntas de parcial sobre Pfaltz:** "Si se usara Pfaltz para implementar un árbol, el puntero link (que encadena los arcos entrantes) sería siempre nulo": **Verdadero**. En un árbol cada nodo tiene un solo arco entrante (un único camino desde la raíz), así que nunca hay un "siguiente entrante". "En Pfaltz, el link del último arco agregado siempre será nulo": **Verdadero**, es el final de la lista.

### Algoritmos de recorrido y distancia

- **Dijkstra:** calcula la distancia mínima desde un nodo origen a todos los demás, tomando los valores de las aristas como distancias. Se explica con dos técnicas de búsqueda, ambas recursivas:
  - **Búsqueda en profundidad (depth first):** avanza al primer vecino, y desde ahí al siguiente, hasta no poder seguir; entonces retrocede y prueba otro arco. Termina al hallar el destino o al agotar las aristas (no hay paso). **No garantiza el camino más corto**, encuentra uno. Hay que marcar los nodos visitados para no entrar en un loop.
  - **Búsqueda en anchura (breadth first):** evalúa primero todos los vecinos directos del origen (los pone en una **cola**), luego los vecinos de esos, y así. No retrocede. Encuentra el **paso más corto en cantidad de aristas**; si las aristas tienen distancias (pesos) eso ya no está garantizado.
- **Floyd-Warshall (clausura transitiva):** matriz n×n (filas = origen) con la distancia mínima de **todos contra todos**. Si no hay forma de llegar se pone ∞.

### Grafos y árboles en bases de datos

- **Relacional:** una tabla de nodos y una tabla de relaciones con **dos FK** a la tabla de nodos (origen y destino).
- **NoSQL:** bases orientadas a grafos (por ejemplo, Neo4j).

### Verdadero o falso de grafos

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 7 | Un grafo con n nodos y n − 1 arcos siempre es un árbol. | **F.** Además debe ser dirigido, acíclico y con camino único entre cada par de nodos |
| 8 | Un grafo con un solo nodo siempre es un árbol. | **V.** Cumple las 4 condiciones (1 vértice = 0 aristas + 1) |
| 11 | Si se usa Pfaltz para implementar un árbol, el puntero link (siguiente entrante) es siempre nulo. | **V.** Cada nodo de un árbol tiene un solo arco entrante |
| 12 | La representación dinámica de un grafo siempre ocupa menos espacio que la estática. | **F.** Depende de la densidad: en grafos densos, los punteros ocupan más que la matriz |
| 13 | La búsqueda en anchura siempre encuentra el camino de menor distancia. | **F.** Encuentra el de menos aristas; con distancias (pesos) eso no está garantizado. La búsqueda en profundidad tampoco lo garantiza |

### Desarrollos de grafos

Escribí tu respuesta dentro del límite de la mesa. Comparala con el modelo.

#### Desarrollo 4. Dé dos ejemplos donde sería necesario un grafo irrestricto

*(final marzo 2022)* Un grafo irrestricto no impone restricciones a la relación: puede tener bucles, relaciones simétricas y ciclos. Ejemplo 1: una red de calles o rutas entre ciudades; hay calles de doble mano (simetría), recorridos que vuelven al punto de partida (ciclos) y varias rutas entre dos ciudades. Ejemplo 2: una red social, donde las amistades son mutuas, hay ciclos de contactos y un usuario puede relacionarse consigo mismo (por ejemplo, una mención propia). Otros: una red de computadoras, el mapa de vuelos entre aeropuertos o los estados de un trámite que puede volver a un estado anterior. Un árbol (restricto) no alcanza en ninguno de estos casos.

#### Desarrollo 5. Representación computacional de grafos: estática vs dinámica

La estática reserva un espacio fijo con todas las relaciones posibles: matriz de adyacencia (nodo origen × destino, con la cantidad de aristas) o de incidencia (nodo × arista). Es más rápida (acceso directo) pero desperdicia espacio en grafos dispersos y no guarda atributos de las relaciones; conviene en grafos pequeños o densos. La dinámica usa punteros y crece con el grafo: lista de adyacencia (cada vértice con su sublista de arcos salientes), dinámica de grado fijo (n punteros por nodo, sin atributos de arista) o Pfaltz (arcos salientes y entrantes en el mismo nodo arco, sin duplicarlos). Es más lenta pero conviene en grafos grandes, dispersos o que cambian mucho.

## 6. Árboles, complejidad y ordenamiento

### Estructuras de datos y árboles

Una estructura de datos es un grafo **dirigido y restricto** que se usa para resolver problemas reales con algoritmos.

| Clase | Regla | Ejemplos |
| --- | --- | --- |
| **Biunívocas** | Cada elemento tiene 0 o 1 predecesor y 0 o 1 sucesor | **Pila** (LIFO: entra y sale por el mismo extremo); **Cola** (FIFO: respeta el orden de llegada); **Lista** (dinámica abierta: se inserta en cualquier posición): lineal (el último apunta a NULL), circular (el último apunta al primero), doblemente enlazada (cada nodo apunta al siguiente y al anterior) |
| **Unívocas** | Un solo predecesor, pero puede haber varios sucesores | **Árboles** |

#### Árbol: definición

Un grafo es un árbol si cumple 4 condiciones: **dirigido**, **acíclico**, **camino único** entre cada par de nodos y **#V = #A + 1** (un vértice más que aristas). Si además tiene **raíz única**, es un **árbol computacional**.

- "Un grafo con n nodos y n − 1 arcos siempre es un árbol": **Falso**, también debe ser dirigido, acíclico y con camino único.
- "Un grafo con un solo nodo es un árbol": **Verdadero**, cumple las 4 condiciones (1 = 0 + 1).

#### Conceptos

- **Grado:** máxima cantidad de hijos de un nodo; el mayor grado de los nodos es el grado del árbol. Grado 2 = **binario**; grado mayor a 2 = **n-ario**.
- **Nivel:** posición de un nodo respecto de la raíz (la raíz está en el nivel 0).
- **Profundidad:** cantidad de niveles del árbol.
- **Hoja o nodo maximal:** nodo sin relaciones salientes (sin hijos).
- **Subárbol principal izquierdo de un nodo:** todos los nodos desde los cuales se puede llegar a él. **Subárbol principal derecho:** todos los nodos a los que se puede llegar desde él.
- **Árbol principal izquierdo:** existe un único nodo cuyo subárbol principal izquierdo es todo el árbol. **Árbol principal derecho:** existe un único nodo cuyo subárbol principal derecho es todo el árbol; ese nodo es la raíz. **Un árbol computacional es principal derecho.**

#### Características

| Tipo | Definición |
| --- | --- |
| Binario | Ningún nodo tiene más de 2 hijos |
| Completo (terminología de la cátedra) | Todos los nodos internos tienen el mismo grado. En un binario completo, cada nodo interno tiene 2 hijos |
| Lleno | Completo y con todas las hojas en el mismo nivel |
| Balanceado | Desde la raíz, la rama izquierda y la derecha tienen la misma cantidad de nodos (pueden diferir en 1) |
| Perfectamente balanceado | Balanceado en **cada** nodo |
| Algebraico o de expresión | Binario: las hojas son constantes (números) y los nodos internos, operadores. Los paréntesis no aparecen: se deducen de la posición |

**Completo vs lleno** (pregunta de parcial): un completo puede tener hojas a distintas profundidades. En un lleno, todas las hojas están en el último nivel. Ejemplo: una raíz con dos hijos y solo uno de ellos con dos hijos propios es un binario completo de 5 nodos.

**Crecimiento:** un binario de h niveles tiene como máximo **2ʰ − 1** nodos. Para grado fijo g > 1, el máximo es **(gʰ − 1) / (g − 1)**. En un ABB balanceado, la búsqueda recorre como máximo un nodo por nivel y es O(log n). Si se degenera en una cadena, puede ser O(n).

#### Implementación en memoria

- **Estática (vector, sin punteros):** se carga por niveles, de izquierda a derecha, con la raíz en la posición 0; los nodos que no existen se guardan como NULL. Solo para árboles de **grado fijo**. En un binario (índice i): hijo izquierdo = 2i + 1; hijo derecho = 2i + 2; padre = parte entera de (i − 1) / 2.
- **Dinámica de grado fijo:** cada nodo tiene sus atributos y un puntero por hijo (izquierdo y derecho en un binario). Se guarda aparte un puntero a la raíz (**front**).
- **Dinámica de grado variable (Knuth):** un árbol n-ario no se puede guardar así; la **transformada de Knuth** lo convierte en **binario**: el puntero izquierdo apunta al **primer hijo** (primogénito) y el derecho al **siguiente hermano**. "Knuth representa un árbol n-ario en una estructura genérica": **Falso**, lo transforma en binario.

#### Barridos (recorridos)

| Barrido | Orden | Recursivo | Aplica a |
| --- | --- | --- | --- |
| Preorden | Raíz → Izquierda → Derecha (RID) | Sí | Cualquier árbol |
| Inorden o simétrico | Izquierda → Raíz → Derecha (IRD) | Sí | **Solo binarios** |
| Postorden | Izquierda → Derecha → Raíz (IDR) | Sí | Cualquier árbol |
| Por niveles (anchura) | Nivel por nivel, de izquierda a derecha | No (usa una cola) | Cualquier árbol |

```
Recursivo(x):
    si x es NULL: return
    print x          -- preorden: acá
    Recursivo(x.izq)
                     -- inorden: el print va acá
    Recursivo(x.der)
                     -- postorden: el print va acá
```

**Ejemplo** con el árbol algebraico de **3 + 5 × 8 − 4 × 2** (raíz −; hijo izquierdo +, con 3 y ×(5, 8); hijo derecho ×(4, 2)):

| Barrido | Salida |
| --- | --- |
| Preorden | − + 3 × 5 8 × 4 2 (notación prefija) |
| Inorden | 3 + 5 × 8 − 4 × 2 (la expresión original, sin paréntesis) |
| Postorden | 3 5 8 × + 4 2 × − (notación polaca inversa) |
| Por niveles | − + × 3 × 4 2 5 8 |

**Clave para el V/F del final:** el **barrido simétrico de un ABB devuelve los datos ordenados** de menor a mayor (**Verdadero**). Preorden se puede hacer en cualquier árbol, simétrico solo en binarios (**Verdadero**).

### Complejidad y árboles de búsqueda

#### Complejidad

- **Complejidad computacional:** cuánto procesa un algoritmo. La **teoría de la complejidad** estudia el costo de ejecución: cantidad de operaciones en función del tiempo y de la cantidad de elementos (n). Hoy las computadoras resuelven en tiempo razonable problemas de orden **lineal o, a lo sumo, polinómico**.
- **Complejidad espacial:** cuánto espacio físico (memoria) necesita el algoritmo.
- Según la cátedra, **son inversamente proporcionales**: ganar en una suele costar en la otra. Se grafica solo el primer cuadrante, porque valores negativos o el origen no tienen sentido. Hoy importa más reducir la computacional.
- **Teoría de la computabilidad:** estudia si un problema se puede expresar como algoritmo efectivo, sin mirar los recursos que consume.

| Orden | Nombre | Ejemplo |
| --- | --- | --- |
| O(1) | Constante | Acceso directo por hash sin colisiones, posición de un vector |
| O(log n) | Logarítmico | Búsqueda en ABB balanceado o en árbol B |
| O(n) | Lineal | Recorrido secuencial; insertion o bubble sobre un vector ya ordenado |
| O(n log n) | Casi lineal | Merge, Heap; Quick en el caso promedio |
| O(n²) | Cuadrático | Selection; Bubble, Insertion y Quick en el peor caso |

#### Árbol de búsqueda

Soporta **búsqueda, inserción y eliminación** de forma eficiente porque las claves no se ubican de forma arbitraria: hay un **criterio de orden**.

**Árbol binario de búsqueda (ABB):** para todo nodo X, las claves de su subárbol izquierdo son **menores** y las de su subárbol derecho, **mayores**. Recorrido en **inorden = claves ordenadas** de menor a mayor. La cátedra lo presenta guardado internamente en un vector.

- **Búsqueda:** se arranca en la raíz y se baja por la rama que corresponde: una lectura por nivel. En el peor caso, lecturas = **log₂(n + 1)** si está balanceado (con 7 claves: log₂ 8 = 3). Por eso conviene tener **la menor cantidad de niveles** posible. Si se insertan claves ya ordenadas, el árbol degenera en una lista y la búsqueda pasa a O(n).

**Criterios de balanceo**

| Criterio | Qué se compara | Dónde |
| --- | --- | --- |
| Balanceado | **Cantidad de nodos** de la rama izquierda vs la derecha (diferencia máxima 1) | Solo en la raíz |
| Perfectamente balanceado | Cantidad de nodos (diferencia máxima 1) | En **cada** nodo |
| AVL | **Cantidad de niveles (altura)** de la rama izquierda vs la derecha (diferencia máxima 1) | En **cada** nodo |

**Balanceado vs AVL** (pregunta de parcial): el balanceado cuenta nodos y solo mira la raíz; el AVL cuenta niveles y lo exige en todo nodo. Mantener un AVL es costoso y a veces no gana nada: si todos los niveles ya están completos, no hay niveles para ahorrar. "Si un ABB es lleno, está balanceado": **Verdadero** (ambas ramas tienen la misma cantidad de nodos).

#### Algoritmos de rotación

Sirven para **balancear** un árbol desbalanceado sin pisar datos: solo mueven punteros. Si la futura raíz está a la **derecha**, se rota a la **izquierda**; si está a la **izquierda**, se rota a la **derecha**.

1. Se elige como nueva raíz el **valor medio** de las claves (con cantidad par hay dos medios: se toma el más cercano a la raíz).
2. Con dos punteros (posición a balancear y clave que la ocupará), si la nueva raíz es el hijo izquierdo: (a) el hijo izquierdo pasa a ser la raíz; (b) la raíz vieja pasa a ser el hijo derecho de la nueva; (c) el hijo derecho de la nueva raíz pasa a ser el hijo izquierdo de la raíz vieja.
3. Si la nueva raíz está más abajo, se repite hasta subirla. Después se recorre por niveles y se balancea cada nodo.

**Ejemplo:** se insertan 30, 20, 10 en un ABB: queda 30 → 20 → 10, todo a la izquierda. La nueva raíz es 20 (valor medio, a la izquierda), así que se rota a la derecha: 20 queda de raíz, con 10 a la izquierda y 30 a la derecha.

#### Altas y bajas en un ABB

- **Alta:** se baja desde la raíz por la rama que corresponde (menor a la izquierda, mayor a la derecha) hasta encontrar un hueco libre, y se inserta como hoja.
- **Baja**, en los tres casos se busca el nodo y se guarda su padre y si es hijo izquierdo o derecho:
  1. **Nodo sin hijos (hoja):** el puntero del padre se pone en NULL.
  2. **Nodo con un hijo:** el puntero del padre pasa a apuntar al único hijo y se libera el nodo.
  3. **Nodo con dos hijos:** se busca el **menor de la rama derecha** (sucesor inorden); su valor **pisa** al del nodo a borrar y se elimina el nodo donde estaba ese menor. Es el único caso que pisa datos. Al final se verifica el balanceo y, si hace falta, se rebalancea.

**Ejemplo de baja con dos hijos:** en un ABB con raíz 50, hijos 30 y 70, y 70 con hijos 60 y 80, borrar 50: el menor de la rama derecha es 60, que pasa a la raíz, y se elimina la hoja 60.

### Métodos de ordenamiento

Ordenan un conjunto de valores **en un momento determinado**: cualquier alta o baja lo vuelve a desordenar. Requieren dos operaciones: **comparar** valores y **moverlos** a su posición. El mejor método depende de la cantidad de elementos, de cuán ordenados vengan y de dónde se ordenen (RAM, disco).

- **Registro:** contiene la **clave** (el valor por el que se ordena, por ejemplo la PK) y los **datos satélite** (el resto).
- **Estable:** mantiene el orden relativo original de los elementos con **claves iguales**. Permite ordenar por claves múltiples (apellido, después nombre, después documento).
- **In situ:** usa el mismo espacio de la entrada (o una memoria extra pequeña y constante); la salida sobrescribe la entrada.
- **Interno:** se ordena en RAM, con acceso fácil y aleatorio. **Externo:** en disco u otro dispositivo, con acceso secuencial o en grandes bloques.
- **Concurrente:** partes del algoritmo pueden ejecutarse en paralelo.

#### Cuadro comparativo

| Método | Idea | Estable | In situ | Concurrente |
| --- | --- | --- | --- | --- |
| **Bubble** (burbuja) | Hasta n − 1 pasadas comparando pares adyacentes e intercambiando; el mayor "burbujea" al final | Sí | Sí | No |
| **Selection** | Busca el menor y lo pone primero, después el segundo menor, etc. (iterativo) | La cátedra lo da como **sí** (la versión clásica con intercambios **no** lo es) | Sí | **No** |
| **Insertion** | Toma el primer elemento de la parte desordenada y lo inserta en su lugar dentro de la parte ordenada | Sí | Sí | No |
| **Shell** | Mejora insertion: preordena sublistas de elementos separados por una distancia (por ejemplo n/2), que se achica hasta 1 | No | Sí | Sí |
| **Merge** | Divide recursivamente en mitades hasta 1 elemento y las fusiona ordenadas | Sí | **No** (memoria extra proporcional a n) | Sí |
| **Quick** | Elige un pivot (cualquier elemento), deja menores a la izquierda y mayores a la derecha y se llama recursivamente | No | Sí (solo usa una pila auxiliar) | Sí |
| **Heap** | Montículo en un árbol binario: saca la raíz (el mayor) y refiltra | No | Sí | No |

| Método | Mejor | Promedio | Peor |
| --- | --- | --- | --- |
| **Bubble** (burbuja) | O(n) (ya ordenado) | O(n²) | O(n²) (orden inverso) |
| **Selection** | O(n²) | O(n²) | O(n²) |
| **Insertion** | O(n) (ya ordenado) | O(n²) | O(n²) (orden inverso) |
| **Shell** | Depende de la secuencia de distancias | Entre O(n log² n) y O(n^(3/2)) según la fuente | O(n²) |
| **Merge** | O(n log n) | O(n log n) | O(n log n) |
| **Quick** | O(n log n) | O(n log n) (pivot en el medio) | **O(n²)** (pivot en un extremo: lista ordenada o inversa) |
| **Heap** | O(n log n) | O(n log n) | O(n log n) |

#### Detalle de cada método

- **Bubble:** el más elemental y uno de los más lentos. Después de k pasadas, los últimos k elementos ya están en su lugar. A veces no hacen falta las n − 1 pasadas (si en una pasada no hubo intercambios, ya está ordenado).
- **Selection:** muy antiperformante y no concurrente; los elementos cambian de lugar dentro del mismo array.
- **Insertion:** eficiente para vectores **chicos y semiordenados**. Lento por la cantidad de intercambios de elementos adyacentes. Complejidad variable.
- **Shell:** evita el peor caso de insertion moviendo elementos muy distantes primero; las sublistas se pueden ordenar en paralelo; la última pasada (distancia 1) es un insertion sobre un vector casi ordenado. Bueno para listas medianas.
- **Merge:** recursivo; el tiempo es n log n **sin importar la entrada**. Fusionar: se compara el primero de A con el primero de B y se pasa el menor a C.
- **Quick:** recursivo, es **el que mejor responde en la mayoría de los casos** (el más rápido en la práctica). Su complejidad **no es constante**: depende del pivot y del orden de los datos.
- **Heap:** trabaja sobre un vector que representa un árbol binario **cargado por niveles** y **de orden parcial** (condición de montículo: cada nodo ≥ sus hijos, así que el mayor está en la raíz). Fases: (1) armar el montículo una vez (**filtrado descendente**); (2) n − 1 veces: llevar la raíz a su posición final, subir la última hoja a la raíz y refiltrar. Tiempo ≈ n · log₂(n + 1). Adecuado para listas grandes con memoria limitada; no depende de cómo vengan los datos.

#### Trampas de V/F

- "Quick sort tiene siempre el mismo orden de complejidad (constante)": **Falso**. Promedio O(n log n), peor caso O(n²).
- "Quick sort sobre datos desordenados tiene menor complejidad que sobre datos ordenados": **Verdadero** (con pivot en un extremo, los datos ordenados son el peor caso).
- "Quick sort no puede ser recursivo": **Falso**, es recursivo por definición.
- "Heapsort siempre es más rápido que burbuja": **Falso**. Con un vector ya ordenado, burbuja es O(n) y heapsort O(n log n). "Siempre" lo hace falso.
- "Heap sort está implementado sobre un árbol binario": **Verdadero**.
- "Merge sort es in situ": **Falso**, necesita memoria extra proporcional a n.
- Algoritmo **iterativo**: selection (o bubble). **Recursivo**: quick o merge.

### Verdadero o falso de árboles y ordenamiento

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 1 | Un barrido simétrico sobre un ABB devuelve un conjunto ordenado de datos. *(Julio de 2022 y 15/12/2026)* | **V.** Inorden (izquierda, raíz, derecha) visita primero los menores, después la raíz y después los mayores, en cada nodo: sale ordenado ascendente |
| 2 | Quick sort tiene siempre el mismo orden de complejidad (constante). *(final)* | **F.** Promedio O(n log n) con el pivot en el medio; peor caso O(n²) con el pivot en un extremo (datos ordenados o inversos) |
| 4 | Heapsort siempre es más rápido que burbuja para ordenar datos desordenados. *(final)* | **F.** "Siempre" lo hace falso: con datos ya ordenados (o casi), burbuja es O(n) y heapsort O(n log n). En el caso promedio sí gana heapsort |
| 5 | El barrido simétrico solo puede hacerse en árboles binarios. | **V.** Requiere un hijo izquierdo y uno derecho para poner la raíz en el medio |
| 6 | El preorden se puede hacer en cualquier árbol; el simétrico, solo en binarios. | **V.** |
| 9 | La transformada de Knuth representa un árbol n-ario en una estructura genérica. | **F.** Lo transforma en un árbol **binario** (primer hijo a la izquierda, hermanos a la derecha) |
| 10 | Si un ABB es lleno, está balanceado. | **V.** Todas las hojas en el último nivel: ambas ramas tienen la misma cantidad de nodos |
| 18 | Quicksort no puede ser recursivo. | **F.** Es recursivo: se aplica a la parte izquierda y a la derecha del pivot (y puede hacerse en paralelo) |
| 19 | Heap sort está implementado sobre un árbol binario. | **V.** Un vector que representa un árbol binario cargado por niveles y de orden parcial |
| 20 | Merge sort es in situ. | **F.** Necesita memoria extra proporcional a la cantidad de elementos |
| 21 | Un método estable conserva el orden relativo de los elementos con igual clave. | **V.** Es la definición; permite ordenar por claves múltiples |
| — | El tiempo de ejecución de cualquier algoritmo de clasificación es directamente proporcional a la cantidad de elementos (20/02/2024) | **F.** La mayoría son O(n log n) u O(n²), no lineales; y además depende de cómo vienen ordenados los datos |
| — | Un árbol binario completo tiene todos los niveles llenos (23/07/2024) | **F.** En un completo, cada nodo interno tiene dos hijos y las hojas pueden estar a distinta profundidad. En un lleno, todas están al mismo nivel |
| — | ABB: si el postorden es 9, 12, 16, 15, 10, el preorden es 10, 9, 12, 15, 16 (03/12/2024) | **F.** La raíz es 10 (el último del postorden). A su izquierda va 9; a su derecha, 15, con 12 y 16 como hijos. El preorden es **10, 9, 15, 12, 16** |
| — | La complejidad computacional mide el espacio que ocupan las estructuras del algoritmo (diciembre de 2026) | **F.** Mide el trabajo en función del tamaño de la entrada. El espacio se analiza con la complejidad espacial |
| — | Las funciones de complejidad computacional pueden ser descendentes a medida que aumenta la entrada (28/07/2026) | **F.** Para los órdenes de crecimiento estudiados. El tiempo observado también depende de la distribución de los datos |

### Desarrollo de ordenamiento

Escribí tu respuesta dentro del límite de la mesa. Comparala con el modelo.

#### Desarrollo 7. Explique estabilidad e in situ en los métodos de ordenamiento

Un método es estable si mantiene el orden relativo original de los registros con igual clave; permite ordenar por claves múltiples (primero por nombre y después, estable, por apellido). Son estables burbuja, inserción y merge; no lo son quick, heap y shell. Un método es in situ si ordena sobre la misma estructura, con memoria extra pequeña y constante (la salida pisa la entrada); lo son burbuja, selección, inserción, shell, quick (solo una pila auxiliar) y heap; merge no, porque necesita memoria proporcional a n.

#### Tres algoritmos de ordenamiento (15/12/2026)

**2.b. Consigna.** Enumerá y explicá al menos tres métodos de ordenamiento en no más de 30 renglones. [Foto del final del 15/12/2026](../03-finales/recopilatorio/2026/final-2026-12-15.jpg)

- **Burbuja:** recorre el vector comparando vecinos e intercambia los que están invertidos. Cada pasada mueve un extremo a su lugar. Su costo promedio y peor es O(n²).
- **Quick Sort:** elige un pivote, particiona el vector alrededor de su valor y ordena recursivamente las particiones. Promedio O(n log n), peor caso O(n²).
- **Merge Sort:** divide el vector en mitades hasta que cada parte tiene un elemento y después mezcla las partes ordenadas. Su costo es O(n log n) y, para arreglos, usa memoria auxiliar.

## 7. Compresión y Huffman

| Tipo | Reversible | Uso |
| --- | --- | --- |
| Con pérdida | No: pierde información al comprimir | Archivos multimedia (imagen, audio, video) |
| Sin pérdida | Sí | Todos los demás archivos (texto, planillas, PDF). **Es el que se estudia** |

**Por qué se puede comprimir:** ASCII usa longitud fija de **1 byte** (2⁸ = 256 caracteres) aunque el archivo use pocos caracteres distintos; se desperdician bits. En Unicode cada caracter ocupa hasta **4 bytes**.

### Algoritmo de Huffman

Compresión **sin pérdida**, muy eficiente con texto. Identifica cada caracter distinto y le asigna un **código de longitud variable según su frecuencia**: cuanto más frecuente, más corto. Cuantos menos caracteres distintos tenga el archivo, mayor es la compresión.

**Estructuras (pregunta típica: "detalle las estructuras de Huffman")**

1. **Tabla de Huffman:** tiene **2n − 1** filas, con **n símbolos distintos**: n hojas y n − 1 nodos internos. Columnas: **status** (flag: ya está en el árbol), **caracter**, **frecuencia**, **código** (arranca en NULL) y **puntero al árbol**.
2. **Árbol de Huffman:** binario, se arma **desde las hojas hacia la raíz**. Todas las hojas son caracteres y todos los caracteres son hojas. Cada nodo tiene **puntero al padre** para poder subir de la hoja a la raíz. Ir a la izquierda = 0; ir a la derecha = 1 (no se guarda, se interpreta).
3. **Pila:** al subir de una hoja a la raíz se apila 0 o 1 en cada paso; al desapilar (LIFO) se obtiene el código leído desde la raíz.

### Ejercicio resuelto

**Consigna.** Dadas las frecuencias E = 3, N = 3, U = 2, espacio (BLK) = 1 y Q = 1, armá el árbol de Huffman, escribí el código de cada símbolo y calculá cuántos bits ocupa el mensaje codificado. Comparalo con los 8 bits por carácter del original. Excluí la cabecera en este cálculo.

**Resolución.** Hay 5 símbolos distintos, así que la tabla tiene 2 × 5 − 1 = **9 filas**.

1. Se ordenan por frecuencia y se unen los de menor frecuencia: **α1 = BLK + Q = 2**.
2. Se sube por la tabla buscando frecuencia 2: **α2 = U + α1 = 4**.
3. **α3 = E + N = 6**.
4. **α4 = α3 + α2 = 10** (la raíz: su frecuencia es el total de caracteres).

| Fila | Status | Caracter | Frecuencia | Código |
| --- | --- | --- | --- | --- |
| 0 | 1 | E | 3 | 00 |
| 1 | 1 | N | 3 | 01 |
| 2 | 1 | U | 2 | 10 |
| 3 | 1 | BLK | 1 | 110 |
| 4 | 1 | Q | 1 | 111 |
| 5 | 1 | α1 | 2 |  |
| 6 | 1 | α2 | 4 |  |
| 7 | 1 | α3 | 6 |  |
| 8 | 1 | α4 | 10 | raíz |

**Cómo sale el código de U:** U es hijo izquierdo de α2, se apila 0; α2 es hijo derecho de α4, se apila 1; α4 no tiene padre. Al desapilar: **10**.

**Ganancia:** 10 caracteres × 8 bits = 80 bits sin comprimir; con Huffman: 3×2 + 3×2 + 2×2 + 3 + 3 = **22 bits**.

### Archivo comprimido y descompresión

- **Cabecera (sin codificar):** cantidad de caracteres distintos y la tabla original con **solo dos columnas: caracter y frecuencia**.
- **Cuerpo (codificado):** cada caracter reemplazado por su código; se graba de a byte y el último se completa con ceros de relleno.
- **No se guardan ni los códigos ni el árbol:** se reconstruyen con la tabla de la cabecera.
- **Para descomprimir hay que identificar 3 cosas:** (1) el **fin de la cabecera** (se conoce su tamaño); (2) el **fin de cada código**, que se detecta al llegar a una **hoja** (si Q = 111 es hoja, no puede existir un código 1, 11 ni 111x); (3) el **código de relleno**, que se descarta porque se sabe cuántos caracteres hay (la frecuencia de la raíz).
- **Algoritmo:** por cada bit se baja desde la raíz (0 izquierda, 1 derecha) hasta una hoja; se emite ese caracter y se vuelve a la raíz. Ejemplo: 01 10 111 → N U Q.

**V/F de parcial:** "La longitud del código variable no puede superar los 8 dígitos": **Falso**. Con ASCII no pasaría, pero con Unicode (hasta 4 bytes por caracter) un código puede superar los 8 bits.

### Verdadero o falso de Huffman

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 14 | La longitud del código de Huffman no puede superar los 8 bits. | **F.** La longitud del código es la profundidad de su hoja y depende de las frecuencias. Una hoja puede estar a más de 8 niveles de la raíz |
| 15 | Huffman es un algoritmo de compresión con pérdida. | **F.** Es sin pérdida: se reconstruye el archivo original exacto |
| 16 | En el archivo comprimido con Huffman se guardan los códigos y el árbol. | **F.** Se guardan la cantidad de caracteres y la tabla caracter-frecuencia; el árbol se reconstruye |
| 17 | La tabla de Huffman tiene 2n − 1 filas (n = caracteres distintos). | **V.** n hojas más n − 1 nodos internos |
| — | El árbol de Huffman es un árbol binario completo (03/12/2024) | **V** (según la cursada): todo nodo interno tiene exactamente 2 hijos |
| — | Si en Huffman el símbolo más largo tiene 15 bits, el árbol tiene 16 niveles (27/02/2024) | **V.** Un código de 15 bits es una hoja a profundidad 15; contando la raíz como nivel 0, hay 16 niveles |
| — | Un árbol de Huffman tiene 2N − 1 nodos, con N igual a la cantidad de caracteres a comprimir (diciembre de 2026) | **F.** La fórmula usa los **símbolos distintos**. ABBA tiene cuatro caracteres y dos símbolos distintos: hay tres nodos |

### Desarrollo de Huffman

Escribí tu respuesta dentro del límite de la mesa. Comparala con el modelo.

#### Desarrollo 6. Detalle las estructuras del algoritmo de Huffman

Tabla de Huffman, con 2n − 1 filas para n símbolos distintos y las columnas status, caracter, frecuencia, código y puntero al árbol. Árbol binario construido de las hojas a la raíz, uniendo los dos nodos de menor frecuencia en un nodo ficticio cuya frecuencia es la suma. Cada hoja representa un símbolo. Cada nodo apunta a su padre. Izquierda = 0 y derecha = 1. Pila: al subir de una hoja a la raíz se apilan los bits y, al desapilar, se obtiene el código. El archivo comprimido lleva una cabecera con la cantidad de caracteres y la tabla caracter-frecuencia, y el cuerpo codificado.

## 8. Modelo relacional y DBMS

- **Base de datos:** conjunto de datos interrelacionados que se ajustan a modelos preestablecidos y recogen información de interés del mundo real.
- **BD vs repositorio de datos:** la BD trae resueltas funcionalidades (DBMS, transacciones, concurrencia, seguridad) que en un repositorio habría que programar.
- **DBMS:** el software (motor) que gestiona la BD y brinda mecanismos eficientes para definir, almacenar y recuperar información.
- **Componentes:** datos (**integrados**: minimizan redundancia; **compartidos**: muchos usuarios en forma concurrente), tecnología (hardware y sistema operativo), programas (el DBMS) y usuarios (**programador de aplicaciones**, **DBA**, **usuarios finales** y otros, como tester o arquitecto).
- **Ventajas de usar una BD:** políticas de seguridad, normas de negocio, menor redundancia, evita inconsistencias, comparte datos, mantiene la integridad e independencia lógica y física de los datos.

### Arquitectura ANSI/SPARC (tres niveles)

| Nivel | Qué describe |
| --- | --- |
| **Externo** | Cómo ve los datos cada usuario: múltiples vistas adaptadas a cada necesidad (según el apunte, se define con DML) |
| **Conceptual (lógico)** | Estructura lógica global: entidades, tipos de datos, relaciones, restricciones e integridad. Hay una única vista y se define con un esquema en **DDL**. Es la interfaz entre los otros dos niveles |
| **Interno (físico)** | Cómo se almacenan y acceden físicamente los datos |

**Objetivos:** vistas de usuario independientes y personalizadas; ocultar los detalles físicos; que el DBA pueda cambiar estructuras sin afectar a los usuarios; que la estructura interna no se vea afectada por cambios en el almacenamiento físico. De ahí salen la **independencia lógica** (cambiar el nivel conceptual sin tocar las vistas externas) y la **independencia física** (cambiar el almacenamiento sin tocar el nivel conceptual).

### Funcionalidades del DBMS

1. **Diccionario de datos o metadata:** datos sobre los datos (tablas y vistas del sistema; en SQL Server, `sys.*`).

2. **Seguridad e integridad:** ver el [capítulo de objetos](#3-objetos-integridad-y-seguridad).

4. **Durabilidad: backup y restore.** El backup copia todo: datos, programas, usuarios y permisos.
   - **Full:** la BD completa. **En frío:** con el motor bajado (sin usuarios). **En caliente:** con el motor andando.
   - **Diferencial acumulativo:** novedades desde el último **full**. El de hoy deja inútil al de ayer.
   - **Diferencial incremental:** novedades desde el **backup anterior** (de cualquier tipo). No invalida los anteriores; para restaurar se necesitan todos.
   - **Backup del log transaccional.**
   - **Replicación:** la información crítica (por ejemplo, transacciones bancarias) se replica con una transacción distribuida en otro servidor o disco externo (por ejemplo, desde un trigger).
5. **Consistencia (no es lo mismo que integridad):** partir de datos válidos, terminar con datos válidos y que todos los usuarios los vean así. Las transacciones sirven para dar consistencia.
6. **Recovery:** se usan los logs transaccionales y el *rollback segment*, donde se guarda la operación inversa de cada cambio. Ante un fallo se deshace desde la última línea hasta la que falló.
7. **Administración física:** los **tablespaces** agrupan lógicamente los **datafiles** donde se guardan los datos de usuario y de sistema. Se define un tamaño inicial (se reserva espacio en disco) y **extensiones** que se agregan cuando se agota. Se pueden separar objetos de volumen constante y objetos que crecen (con alarmas por porcentaje ocupado).
8. **Optimización del acceso:** el motor elige el **plan de ejecución** más performante (por ejemplo, qué índice usar).
9. **Concurrencia, logs, auditoría y control de recursos:** se registra en logs todo lo que pasa en la BD.

### Modelo relacional y checksum

- **Modelo relacional:** una plataforma es una base de datos relacional si implementa los tres componentes del modelo de Codd:
    1. **Estructura:** toda la información se representa en **relaciones** (tablas). Cada tabla tiene **tuplas** (filas) y **atributos** (columnas) con un **dominio** definido. Los valores son atómicos, no hay filas duplicadas y el orden de filas y columnas no importa.
    2. **Manipulación:** el acceso se hace con operaciones del **álgebra relacional** (selección, proyección, JOIN, unión, diferencia), cuyo resultado es otra relación. Se expresan en un lenguaje declarativo (SQL) que trabaja **por conjuntos** de filas, no registro por registro.
    3. **Integridad:** el motor hace cumplir las restricciones. **De entidad:** cada fila se identifica por una clave primaria única y no nula. **Referencial:** una clave foránea referencia una fila existente o es NULL. **De dominio:** tipos de dato, CHECK y NOT NULL.
- **Reglas de Codd que suman en la respuesta:**
    - **Acceso garantizado:** todo dato se alcanza con tabla + clave primaria + columna, sin punteros físicos.
    - **Tratamiento de nulos:** NULL representa un valor faltante, distinto de 0 o de un texto vacío.
    - **Catálogo relacional:** la metadata (tablas, columnas, restricciones) también se guarda en tablas y se consulta con el mismo lenguaje.
    - **Independencia física y lógica:** cambiar el almacenamiento o la estructura no obliga a reescribir las aplicaciones.
    - **No subversión:** ningún acceso de bajo nivel puede saltear las reglas de integridad.
- **Checksum:** valor calculado a partir de los datos antes de almacenarlos o transmitirlos. Al leerlos o recibirlos se recalcula con el mismo algoritmo y se compara con el valor original. Una diferencia indica una alteración. Dos contenidos distintos pueden producir el mismo valor, así que sirve para **detectar errores** con las limitaciones del algoritmo.

- La PK y la FK son restricciones del modelo lógico.
- A veces se **desnormalizan** tablas para mejorar la performance.
- Un motor relacional usa el **álgebra relacional** para resolver las consultas.

### Verdadero o falso de bases de datos

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 44 | El backup diferencial incremental de hoy deja inútil al de ayer. | **F.** Eso pasa con el acumulativo; el incremental guarda solo lo nuevo desde el backup anterior y se necesitan todos |

### Desarrollos de bases de datos

Escribí tu respuesta dentro del límite de la mesa. Comparala con el modelo.

#### Desarrollo 11. Backup y restore

El backup copia todo: datos, programas, usuarios y permisos. El full copia la base completa, en frío (con el motor detenido) o en caliente (con el motor andando). El diferencial acumulativo guarda las novedades desde el último full, así que cada uno reemplaza al anterior y para restaurar alcanza con el full y el último acumulativo. El diferencial incremental guarda las novedades desde el backup anterior y para restaurar se necesitan el full y todos los incrementales en orden. Se complementa con el backup del log transaccional y la replicación de la información crítica en otro servidor. El restore usa esos backups y el recovery aplica los logs para llevar la base a un estado consistente.

#### Desarrollo 12. Arquitectura ANSI/SPARC

Separa la base en tres niveles. El externo contiene las múltiples vistas de los usuarios, adaptadas a cada necesidad. El conceptual tiene la estructura lógica global (entidades, relaciones, tipos, restricciones e integridad), es único y se define en DDL. El interno describe el almacenamiento y el acceso físico. Objetivos: vistas independientes y personalizadas, ocultar los detalles físicos y permitir que el DBA cambie estructuras sin afectar a los usuarios. De ahí salen la independencia lógica (cambiar el nivel conceptual sin tocar las vistas) y la física (cambiar el almacenamiento sin tocar el nivel conceptual).

#### Desarrollo 15. Explique la funcionalidad de checksum

*(09/12/2025 y 15/12/2026)* Se calcula un valor de control a partir de los datos y se lo almacena o transmite junto a ellos. Al recuperarlos se vuelve a calcular con el mismo algoritmo. Si los valores difieren, se detectó una alteración. Por ejemplo, una página de disco puede llevar un valor de control para detectar corrupción al leerla. Los valores coincidentes ofrecen una verificación con las limitaciones del algoritmo, ya que puede haber colisiones.

#### Desarrollo 18. ¿Qué condiciones debe cumplir una plataforma para ser una base de datos relacional?

*(03/03/2026, en no más de 15 renglones)* Tiene que implementar los tres componentes del modelo relacional:

1. **Estructura:** los datos se representan en relaciones (tablas) de tuplas (filas) y atributos (columnas con dominio). Valores atómicos, sin filas duplicadas y sin importar el orden de filas y columnas.
2. **Manipulación:** operaciones del álgebra relacional (selección, proyección, JOIN, unión, diferencia) que producen otras relaciones, expresadas en un lenguaje declarativo (SQL) que opera por conjuntos.
3. **Integridad:** el motor hace cumplir la integridad de entidad (PK única y no nula), la referencial (la FK apunta a una fila existente o es NULL) y la de dominio (tipos, CHECK, NOT NULL).

Para completar, sumá dos o tres reglas de Codd: acceso garantizado por tabla + PK + columna, tratamiento sistemático de NULL, catálogo guardado en tablas, independencia física y lógica de los datos, y no subversión de la integridad.

## 9. Business Intelligence, OLAP y Data Warehouse

**Business Intelligence:** conjunto de metodologías, herramientas y estructuras de almacenamiento que reúnen, depuran y transforman **datos en información integrada**, que al analizarse se convierte en **conocimiento** para optimizar la toma de decisiones.

### Dato, información y conocimiento

- **Dato:** mínima unidad semántica, elemento primario de la información; **solo no tiene valor** ni ayuda a decidir. Puede ser interno (de la organización) o externo (del contexto); objetivo o subjetivo; cualitativo o cuantitativo.
- **Información:** datos procesados o relacionados con un significado. Un dato se vuelve información al **contextualizarlo** (para qué y dónde se generó), **categorizarlo** (unidades de medida), **calcularlo** (proceso matemático o estadístico), **corregirlo** (eliminar errores) o **condensarlo** (resumirlo o agregarlo).
- **Conocimiento:** marco conceptual para incorporar información nueva y decidir. La información se vuelve conocimiento por **comparación** con otros elementos, **predicción de consecuencias**, **búsqueda de conexiones** y **conversación** con otros portadores de conocimiento.

### OLTP vs OLAP

|  | OLTP (On-Line Transaction Processing) | OLAP (On-Line Analytical Processing) |
| --- | --- | --- |
| Modelo | **Transaccional**: ejecuta transacciones; asociado a ACID | **Analítico** (la cátedra lo llama "modelo relacional" porque relaciona la información) |
| Usuarios | **Muchos**, de rango operativo, crean y actualizan registros individuales | **Pocos**, de alto rango (analistas, gerentes) que quieren vistas de alto nivel |
| Procesa | **Datos** | **Información** |
| Almacenamiento | **Normalizado** | **Desnormalizado** (se puede normalizar en las dimensiones) |
| Nivel de detalle | Cada transacción | Global, por **dimensiones** (patrones de interés) |
| Actualización | Continua, por transacción | Por **bloques**, de múltiples fuentes; datos **no volátiles** (persistentes) |
| Optimizado para | Actualizaciones | Análisis y consultas |
| Proporción | 99 % de los sistemas (sistemas "operativos") | 1 % (sistemas para la toma de decisiones) |
| Base | Bases relacionales | Bases **multidimensionales** (se puede hacer OLAP sin ellas, pero no conviene) |

**Por qué OLAP duplica los datos** en lugar de consultar los sistemas de origen:

1. **Ejecución:** acceso muy rápido con una estructura optimizada, sin afectar a los sistemas operativos.
2. **Múltiples fuentes:** unir sistemas con codificaciones y periodicidades distintas es complejo.
3. **Filtrado:** los sistemas transaccionales tienen muchos datos que hay que filtrar antes de analizar.
4. **Ajuste y modificación:** sucursales con contabilidades distintas, estructuras distintas, datos externos (demográficos, publicidad).
5. **Actualización y consistencia:** las fuentes pueden estar en distintos estados de actualización.
6. **Historia:** el tiempo como dimensión permite análisis de varios años.
7. **Distintas perspectivas:** combinar almacenes y elegir el nivel de resumen.
8. **Actualización de datos:** separar la base OLAP evita pisar datos operacionales en uso.

### Bases de datos multidimensionales

- La información se analiza en un **cubo** formado por la intersección de las **dimensiones** (por ejemplo, tiempo × producto × región). Analizar es **fijar una variable** y ver los resultados (fijado el tiempo, cuánto se vendió por región).
- **Granularidad:** una vez definida la unidad más chica de una dimensión, no se puede obtener información más detallada (con semanas se sacan meses o trimestres, pero no días).
- **Problema de dispersión (sparsely populated):** al agregar dimensiones, la cantidad de celdas crece muy rápido y muchas quedan vacías (hasta el 95 %).
- **Técnicas para la capa interna:** **hipercubo** (todo en un único cubo) y **multicubo** (varios cubos más chicos y densos, con distintas dimensiones).

### Data Warehouse

**Definición:** base de datos corporativa que **integra y filtra** información de distintas fuentes para analizarla con gran velocidad de respuesta. Colección de **datos históricos e integrados** para la toma de decisiones estratégicas.

**Funcionalidades:** integrar bases heterogéneas; consultas complejas no predefinidas con resultados gráficos y distintos niveles de agrupamiento; agrupar y desagrupar en forma interactiva (drill-down y roll-up); analizar problemas por dimensiones; controlar la calidad de los datos.

**Características:**

- **Orientado a sujetos:** organizado alrededor de los temas principales del negocio.
- **Integrado:** los datos se integran antes de entrar.
- **Temático:** solo entra lo necesario para generar conocimiento.
- **Variante en el tiempo:** guarda historia.
- **Simple de manejar:** solo carga inicial y consultas, sin updates.
- **No volátil:** se lee pero no se modifica.

**Modelo dimensional:**

- **Tabla de hechos:** contiene las **métricas** (cantidades, montos). Su PK está formada por las claves de las dimensiones, que son **todas FK** (como la Fact\_table de la guía T-SQL 5).
- **Dimensiones:** los ejes de análisis (tiempo, producto, cliente, zona).
- **Data mart:** DW de un área. **Modelo estrella:** cada dimensión es **una sola tabla** (desnormalizada, no cumple alguna forma normal). **Copo de nieve:** al menos una dimensión tiene **más de una tabla** (normalizada).
- **Constelación de estrellas:** varias tablas de hechos que comparten dimensiones (el apunte de la cátedra lo define con dudas como un DW cuyas dimensiones tienen una sola tabla).
- **ETL (Extract, Transform, Load):** proceso que extrae de las fuentes, transforma (filtra, ajusta, integra) y carga el DW.

### Data Mining

**Data Mining** aplica algoritmos a grandes conjuntos de datos, por ejemplo los de un Data Warehouse, para descubrir patrones y apoyar decisiones. Se preparan los datos, se eligen las variables y el método, y se validan los resultados. Puede ser **descriptivo** (encontrar grupos de clientes con hábitos parecidos) o **predictivo** (estimar quién probablemente deje un servicio). Ejemplo de aplicación comercial: detectar productos que suelen comprarse juntos y usar ese patrón para definir promociones.

### ETL y staging area

**Consigna.** Explicá las tres etapas de ETL, qué función cumple la staging area y qué tareas se hacen ahí antes de cargar el Data Warehouse.

**Resolución.**

- **ETL (Extract, Transform, Load):** extraer los datos de las fuentes (OLTP, archivos), transformarlos (limpiar, estandarizar, integrar codificaciones, calcular) y cargarlos en el Data Warehouse.
- **Staging area:** zona intermedia donde quedan los datos extraídos antes de cargarlos. Ahí se hacen la depuración (formatos estándar, valores faltantes) y la conversión a la estructura del DW, sin afectar a los sistemas de origen ni al DW.

### Verdadero o falso de BI

Tapá la última columna, decidí y justificá cada respuesta en una frase.

| # | Afirmación | Respuesta y justificación |
| --- | --- | --- |
| 48 | OLAP almacena la información normalizada. | **F.** OLAP la desnormaliza; OLTP normaliza |
| 49 | Un Data Warehouse es volátil. | **F.** Es no volátil: se carga y se consulta, no se modifica |
| 50 | En el modelo estrella, cada dimensión tiene una sola tabla. | **V.** Si una dimensión tiene más de una tabla, es copo de nieve |

### Desarrollos de BI

Escribí tu respuesta dentro del límite de la mesa. Comparala con el modelo.

#### Desarrollo 8. Diferencias entre OLTP y OLAP

OLTP es el modelo transaccional (99 % de los sistemas): muchos usuarios operativos crean y actualizan registros individuales, los datos están normalizados y a nivel de detalle, y está optimizado para actualizaciones y asociado a ACID. OLAP es el modelo analítico (1 %): pocos usuarios de alto rango analizan información global por dimensiones; los datos están desnormalizados, son históricos y no volátiles, se cargan por bloques desde múltiples fuentes y se guardan en bases multidimensionales o data warehouses optimizados para consultas. OLAP duplica los datos operativos por performance, integración de fuentes, filtrado, ajuste, historia y para no interferir con la operación.

#### Desarrollo 16. Explique Data Mining en cuanto a ejecución, aplicación, tipo y funcionalidad

*(02/12/2025)* Es el uso de técnicas algorítmicas para descubrir patrones útiles en grandes volúmenes de datos. Se seleccionan y limpian los datos, se aplica un método y se evalúa el resultado. Puede ser descriptivo (por ejemplo, segmentar clientes) o predictivo (estimar demanda). En comercio, permite descubrir productos que se compran juntos y decidir cómo armar promociones. El Data Warehouse puede aportar los datos históricos integrados sobre los que se ejecuta el análisis.

## 10. Simulacros, repaso y fuentes

Resolvé el enunciado completo con el tiempo del [plan de estudio](../PLAN-DE-ESTUDIO.md). Usá las tablas de esta sección para llegar a cada resolución cuando termines.

### Simulacro de diciembre de 2026

[Enunciado completo](../03-finales/enunciados/Simulacros-2026.md#diciembre-de-2026--usuarios-e-ingresos)

| Punto | Corrección |
| --- | --- |
| 1.a y 1.b | [V/F de árboles y ordenamiento](#verdadero-o-falso-de-árboles-y-ordenamiento) y [V/F de Huffman](#verdadero-o-falso-de-huffman) |
| 2.a y 2.b | [Árbol B, split y fusión](#desarrollo-14-explique-el-árbol-b-como-acceso-a-datos-con-split-y-fusión) y [objetos de seguridad](#desarrollo-13-mencione-dos-objetos-de-base-de-datos-que-pueden-brindar-seguridad-y-explique-cómo-los-usaría) |
| 3.a y 3.b | [Último acceso](#usuarios-e-ingresos-último-acceso-diciembre-de-2026) y [borrado en cascada](#usuarios-e-ingresos-borrado-en-cascada-diciembre-de-2026) |

### Simulacro del 28/07/2026

[Enunciado completo](../03-finales/enunciados/Simulacros-2026.md#28-de-julio-de-2026--carreras-y-caballos)

| Punto | Corrección |
| --- | --- |
| 1.a y 1.b | [V/F de acceso a datos](#verdadero-o-falso-de-acceso-a-datos) y [V/F de árboles y ordenamiento](#verdadero-o-falso-de-árboles-y-ordenamiento) |
| 2.a y 2.b | [Hashing y árbol B/B+](#desarrollo-1-compare-hashing-y-árbol-b-como-métodos-de-acceso-a-datos) y [objetos de seguridad](#desarrollo-13-mencione-dos-objetos-de-base-de-datos-que-pueden-brindar-seguridad-y-explique-cómo-los-usaría) |
| 3.a y 3.b | [Autojoin de Carreras](#carreras-y-caballos-autojoin-28072026) y [regla de posición y cantidad](#carreras-y-caballos-posición-y-cantidad-de-participantes-28072026) |

### Mesa del 15/12/2026

- **V/F:** [propietario de un esquema](#verdadero-o-falso-de-objetos-e-integridad) y [barrido simétrico de un ABB](#verdadero-o-falso-de-árboles-y-ordenamiento).
- **Desarrollo:** [checksum](#desarrollo-15-explique-la-funcionalidad-de-checksum) y [tres algoritmos de ordenamiento](#tres-algoritmos-de-ordenamiento-15122026).
- **Práctica:** [tipos de triggers, varias respuestas](#tipos-de-triggers-opciones-múltiples-15122026) y [numerar países en ANSI SQL](#países-numeración-alfabética-sin-row_number-15122026).

[Foto del final del 15/12/2026](../03-finales/recopilatorio/2026/final-2026-12-15.jpg)

### Otras consignas de finales

Abrí la fuente de cada mesa para ver la pregunta original y usá la última columna después de responder.

| Mesa | Pregunta o trampa | Qué repasar |
| --- | --- | --- |
| [02/12/2025](../06-fuentes-actualizacion/telegram-extractos.md#2-de-diciembre-de-2025--seguridad-data-mining-y-vistas) | Seguridad, Data Mining, creación de una vista con ORDER BY y conversión a entero | Desarrollos 13 y 16. Si falla el CREATE VIEW, las sentencias que dependen de esa vista fallan (si todavía no existía). En SQL Server, para contar valores convertibles a int usá `COUNT(TRY_CONVERT(int, campo1))` junto con `COUNT(*)` |
| [09/12/2025, teoría](../03-finales/recopilatorio/2025/final-2025-12-09-teoria.jpg) · [práctica](../03-finales/recopilatorio/2025/final-2025-12-09-practica.jpg) | Checksum, ETL y staging, y un ejercicio de agregación sin subconsultas | Desarrollo 15, [ETL y staging](#etl-y-staging-area) y el recetario del capítulo 1. Si un JOIN multiplica filas, calculá la cardinalidad antes de elegir el COUNT |
| [24/02/2026](../03-finales/recopilatorio/2026/final-2026-02-24.jpg) | Plan de ejecución, split y fusión, y reescritura en ANSI SQL sin LEFT JOIN | Desarrollos 14 y 17. Para un único dato de la tabla derecha, una subconsulta escalar correlacionada por su PK y COALESCE pueden reemplazar la búsqueda y el valor por defecto. Adaptá también las funciones de fecha al dialecto pedido |
| [14/07/2026](../06-fuentes-actualizacion/telegram-extractos.md#14-de-julio-de-2026--ejercicio-repetido) | Volvió el práctico de Alojamientos y Feriados de febrero de 2024. En teoría pidieron aislamiento, anomalías y grafos | Capítulos 1, 2 y 5. Ensayá la diferencia entre filtrar en el ON y en el WHERE |

[Índice de fuentes y copias en el repo](../06-fuentes-actualizacion/README.md) · [Compilado de finales 2018–2026](https://docs.google.com/document/d/1lKQK4juA_BwxedK2KfHkfJBmoNYngXcvw4gftO6P-JY/edit?tab=t.b4vzpjglpm59) · [Diapositivas de SQL](../06-fuentes-actualizacion/cursada/sql.pptx)

### Machete de una página

| Tema | Lo que hay que saber sí o sí |
| --- | --- |
| Árbol | Dirigido + acíclico + camino único + #V = #A + 1. Binario de h niveles: máximo 2ʰ − 1 nodos |
| Barridos | Pre RID (todos) · In IRD (solo binarios; en un ABB da los datos ordenados) · Post IDR · Niveles (no recursivo) |
| Grafos | Estática (matrices): rápida; pequeños o densos · Dinámica (lista, grado fijo, Pfaltz): grandes, dispersos o cambiantes · Profundidad: un camino cualquiera · Anchura: el de menos aristas · Floyd: todos contra todos |
| Huffman | Sin pérdida · 2n − 1 nodos para n símbolos distintos · Tabla, árbol y pila · Cabecera: cantidad de caracteres y tabla de frecuencias |
| Hashing | Funciones: dobles (XOR), cuadrado medio, módulo · Tabla de tamaño primo · Estático: re-hash = mod(pos + primo grande), bajas lógicas · Dinámico (chaining): listas, bajas físicas · Sin rangos |
| Árbol B / B+ | m-ario, hojas al mismo nivel, O(log n), min E/S, split y fusión · B+: hojas enlazadas: rangos y ORDER BY |
| ACID | Atomicidad (todo o nada) · Consistencia (estado válido a válido) · Aislamiento (niveles) · Durabilidad (persistencia, backup) |
| ANSI/SPARC | Externo (vistas) · Conceptual (DDL, uno solo) · Interno (físico) · Independencia lógica y física |
| Integridad | Entidad: PK · Referencial: FK · Semántica: CHECK, DEFAULT, UNIQUE, NOT NULL · Orden: constraints, triggers o SP, vistas WITH CHECK OPTION |
| Objetos | Seguridad: vista con SELECT limitado y SP con EXECUTE para una operación controlada · Snapshot: guarda resultados y se refresca · Función: utilizable en SELECT |
| Trigger | AFTER o INSTEAD OF (no hay BEFORE) · inserted y deleted · Uno por sentencia (aun con 0 filas) · Misma transacción que el evento |
| OLAP | Análisis por dimensiones, datos históricos, desnormalización · OLTP: operaciones cotidianas, datos normalizados y transacciones |
| DW | Orientado a sujetos, integrado, temático, variante en el tiempo, simple, no volátil · Hechos (métricas, PK = FK de dimensiones) · Estrella vs copo de nieve |

| Nivel de aislamiento | Sucia | No repetible | Fantasma | Bloqueo de lectura |
| --- | --- | --- | --- | --- |
| READ UNCOMMITTED | Sí | Sí | Sí | Ninguno |
| READ COMMITTED (por defecto) | No | Sí | Sí | S, se suelta al terminar la lectura |
| REPEATABLE READ | No | No | Sí | S hasta el fin |
| SERIALIZABLE | No | No | No | S + rango, hasta el fin |

| Método | Mejor | Promedio | Peor | Estable | In situ |
| --- | --- | --- | --- | --- | --- |
| Bubble | n | n² | n² | Sí | Sí |
| Insertion | n | n² | n² | Sí | Sí |
| Selection | n² | n² | n² | Según la cátedra, sí | Sí |
| Shell | — | entre n log² n y n^(3/2) | n² | No | Sí |
| Merge | n log n | n log n | n log n | Sí | No |
| Quick | n log n | n log n | n² | No | Sí |
| Heap | n log n | n log n | n log n | No | Sí |

**SQL en pocas líneas:** WHERE filtra filas y HAVING filtra grupos. Para conservar todas las filas de un LEFT JOIN, aplicá los filtros de coincidencia en el ON. MAX sin valores devuelve NULL, que podés sustituir con COALESCE. Dos relaciones 1 a N pueden multiplicar ambos COUNT. Para TOP en los dos extremos, ordená por separado en dos IN.

**Prácticos recientes:** último acceso con LEFT JOIN y MAX · Borrado padre/hijos con INSTEAD OF DELETE en el padre · Restricción por grupo con AFTER, inserted y deleted · Dos SELECT con S retenido y dos UPDATE en espera → deadlock.
