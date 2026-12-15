# GDD-Final

Material completo para preparar el **final de Gestión de Datos (UTN-FRBA, Ingeniería en Sistemas de Información)**: un resumen unificado con toda la teoría y la práctica, los resúmenes de la cursada, finales anteriores resueltos, la guía de ejercicios resuelta y ejercicios de parciales de SQL y T-SQL.

> **Plan de estudio:** [`PLAN-DE-ESTUDIO.md`](PLAN-DE-ESTUDIO.md) arma los 8 días antes del final, día por día. Dice qué secciones leer, qué ejercicios hacer y qué finales usar como simulacro, ordenado por los temas que más se toman.
>
> **Por dónde empezar:** el [resumen unificado en PDF](01-resumen-unificado/Resumen-final-GDD.pdf) (o su versión [Markdown](01-resumen-unificado/Resumen-final-GDD.md)) reúne todo el material en un solo lugar. El resto del repo son las fuentes originales y la práctica completa.
>
> **Material de 2025–2026:** [fotos de los finales, extractos del chat y apuntes de cursada](06-fuentes-actualizacion/README.md). Las resoluciones de los dos simulacros están en la sección 21 del resumen.

---

## Contenido

- [Estructura del repositorio](#estructura-del-repositorio)
- [Formato del final](#formato-del-final)
- [Temas de la materia](#temas-de-la-materia)
- [Finales resueltos](#finales-resueltos)
- [Guía de ejercicios](#guía-de-ejercicios)
- [Parciales](#parciales)
- [Modelo de datos de la cátedra](#modelo-de-datos-de-la-cátedra)
- [Errores corregidos en las soluciones originales](#errores-corregidos-en-las-soluciones-originales)
- [Plan de estudio sugerido](#plan-de-estudio-sugerido)
- [Notas](#notas)

---

## Estructura del repositorio

```
GDD-Final/
├── README.md
├── PLAN-DE-ESTUDIO.md             ← plan de 8 días con simulacros de 2026
├── 01-resumen-unificado/          ← fuente única de estudio
│   ├── Resumen-final-GDD.pdf (A4; sección 21: finales de 2025–2026)
│   └── Resumen-final-GDD.md       (misma versión en Markdown, se lee en GitHub)
├── 02-resumenes-teoria/           ← resúmenes originales de la cursada
│   ├── GDD-Teoria.pdf             (el más completo: 56 págs., con preguntas de parcial)
│   ├── Resumen-Teoria-BD.pdf      (31 págs., preguntas de parcial resueltas)
│   ├── Resumen-Definitivo-GDD.pdf (21 págs., versión condensada)
│   ├── Resumen-Base-de-Datos.pdf  (16 págs., casi idéntico al anterior)
│   ├── Mi-Resumen.docx            (incluye anomalías de concurrencia)
│   └── recopilatorio/             ← resúmenes y bancos de preguntas de finales
│       ├── Resumen GGDD.pdf
│       ├── Resumen Aislamientos.pdf
│       ├── Teóricas GDD.pdf
│       ├── VF y desarrollables reinosa para ctrl_f (1).pdf
│       └── [teoria]-respuestas-vof-desarrollo.py   (banco de V/F con respuestas)
├── 03-finales/
│   ├── enunciados/                ← finales de 2022 (fotos)
│   │   ├── Final-2022-07-Julio.jpg
│   │   └── Final-2022-03-Marzo-pag1.jpg
│   ├── resueltos/                 ← resolución completa y justificada
│   │   ├── Final-2022-07-Julio-resuelto.md
│   │   ├── Final-2022-03-Marzo-resuelto.md
│   │   ├── Final-2024-03-05-resuelto.md
│   │   ├── Final-2024-04-especial-y-2024-10-18-resuelto.md
│   │   ├── Final-2024-07-30-resuelto.md
│   │   ├── Final-2024-12-10-resuelto.md
│   │   └── Final-2024-12-17-resuelto.md
│   └── recopilatorio/             ← finales de 2017 a 2026, por año
│       ├── 2017/ 2018/ 2019/ 2020/ 2021/
│       ├── 2023-y-anteriores/
│       └── 2024/ 2025/ 2026/
├── 04-guia-ejercicios/
│   └── Guia-resuelta-SQL-y-TSQL.sql   (18 ejercicios de SQL + 13 de T-SQL)
├── 05-parciales/
│   ├── Parciales-SQL-resueltos.sql    (consultas de parciales 2023-2024)
│   └── Parciales-TSQL-resueltos.sql   (triggers, funciones y SP de parciales)
└── 06-fuentes-actualizacion/     ← índice de fuentes, apuntes de cursada y aportes de Telegram
```

---

## Formato del final

| Parte | Qué piden | Puntaje |
|---|---|---|
| 1.a y 1.b | Verdadero o falso. Justificar según la consigna | +1 si está bien, **−1 si está mal** |
| 2.a y 2.b | Teoría para desarrollar, con el límite de renglones que indique la hoja | 2 puntos cada una |
| 3.a y 3.b | Consultas SQL, objetos de base de datos, análisis de consultas o concurrencia, según la mesa | 2 puntos cada uno |

- Para aprobar hacen falta **6 puntos y al menos un ejercicio práctico correcto**.
- En todo ejercicio con código hay que **aclarar el motor** (por ejemplo, *Motor: SQL Server*).
- Un V/F mal contestado **resta**: si hay dudas reales, conviene dejarlo en blanco.

---

## Temas de la materia

Cada tema remite a su sección en el [resumen unificado](01-resumen-unificado/Resumen-final-GDD.md).

| # | Tema | Contenido |
|---|---|---|
| 0 | Cómo es el final | Puntaje, estrategia para V/F, desarrollo y práctica |
| 1 | **Grafos** | Definiciones, clasificación (restricto, irrestricto, equivalente), caracterización, representación estática y dinámica (matrices, lista de adyacencia, grado fijo, Pfaltz), Dijkstra, búsqueda en profundidad y en anchura, Floyd-Warshall |
| 2 | **Estructuras y árboles** | Pilas, colas y listas; definición de árbol (#V = #A + 1); árbol completo, lleno y balanceado; implementación en vector y transformada de Knuth; barridos pre, in, post y por niveles |
| 3 | **Complejidad, ABB y AVL** | Complejidad computacional y espacial, órdenes O(), ABB, criterios de balanceo, rotaciones, altas y bajas |
| 4 | **Compresión y Huffman** | Compresión con y sin pérdida; tabla, árbol y pila; ejercicio de compresión y descompresión resuelto |
| 5 | **Métodos de ordenamiento** | Bubble, Selection, Insertion, Shell, Merge, Quick y Heap: cuadro de complejidad, estabilidad e in situ |
| 6 | **Acceso a datos** | Índices, hashing (funciones de dobles y de cuadrado medio, colisiones, estático vs dinámico), árbol B y B+, comparación entre hashing y árbol B |
| 7 | **Teoría de bases de datos** | DBMS, ACID, arquitectura ANSI/SPARC, funcionalidades (seguridad, integridad, backup, recovery, tablespaces) |
| 8 | **Transacciones y concurrencia** | COMMIT y ROLLBACK, anomalías, niveles de aislamiento, bloqueos S, U y X, deadlock |
| 9 | **Objetos de base de datos** | Vistas, snapshots, índices, IOT, tablas temporales, secuencias, DBLink, constraints, funciones, SP, triggers y cursores |
| 10 | **BI, OLAP y Data Warehouse** | Dato, información y conocimiento; OLTP vs OLAP; bases multidimensionales; Data Warehouse; modelo estrella y copo de nieve |
| 11 | Modelo de la cátedra | Tablas y uniones que se repiten en la guía y los parciales |
| 12 | **SQL: reglas y patrones** | Orden de ejecución, NULL, JOIN, GROUP BY y HAVING; recetario de patrones de parcial |
| 13 | Consultas resueltas | 13 consultas de finales, de la guía y de parciales, con la trampa de cada una |
| 14 | Multiple choice | 7 ejercicios con opciones y respuestas justificadas al final de la sección |
| 15 | Concurrencia resuelta | Líneas de tiempo con SERIALIZABLE, READ COMMITTED y READ UNCOMMITTED, y lecturas fantasma |
| 16 | **T-SQL** | Plantillas (funciones, SP, triggers, cursores, TRY/CATCH) y 8 ejercicios resueltos |
| 17 | Banco de V/F | 53 afirmaciones con su justificación |
| 18 | Preguntas para desarrollar | 18 respuestas modelo con temas de las mesas recientes |
| 19 | Machete | Una página con lo imprescindible |
| 20 | **Anexo: temas frecuentes 2023–2024** | Autorreferencia (Persona), tipos de JOIN, multiple choice de cantidad de filas, triggers de la práctica, INSERT concurrente con PK duplicada, índices y performance, ETL y staging, V/F recientes |
| 21 | **Anexo: finales 2025–2026** | Simulacros de Usuarios/Ingresos y Carreras/Caballos, multiplicación de filas, interbloqueo, TOP de ambos extremos y preguntas breves |

---

## Finales resueltos

| Final | Temas | Resolución |
|---|---|---|
| [Julio 2022](03-finales/enunciados/Final-2022-07-Julio.jpg) | V/F: barrido simétrico en un ABB, complejidad de quicksort · Desarrollo: hashing vs árbol B, propiedades ACID · Práctica: TOP 5 primeros y últimos, multiple choice con GROUP BY | [Resuelto](03-finales/resueltos/Final-2022-07-Julio-resuelto.md) |
| [05/03/2024](03-finales/recopilatorio/2024/05-03-24.jpg) | V/F: CHECK vs trigger, aislamiento y deadlocks · Desarrollo: OLTP vs OLAP, ACID · Práctica: tabla Numeros (Σ i) y reescritura con una sola tabla | [Resuelto](03-finales/resueltos/Final-2024-03-05-resuelto.md) |
| [30/07/2024](<03-finales/recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) | V/F: hash vs B+, REPEATABLE READ · Desarrollo: objetos de integridad, OLTP vs OLAP · Práctica: trigger para borrar provincias, INSERT concurrente | [Resuelto](03-finales/resueltos/Final-2024-07-30-resuelto.md) (con las respuestas de la cátedra) |
| [Abril 2024](03-finales/recopilatorio/2024/final-especial-abri-24l.jpg) y [18/10/2024](03-finales/recopilatorio/2024/final-18-10-24.jpg) | V/F: GROUP BY, Huffman, hashing, CHECK · Desarrollo: JOIN, ordenamiento, transaccionalidad, modelo estrella · Práctica: Persona (abuelos e hijos) | [Resuelto](03-finales/resueltos/Final-2024-04-especial-y-2024-10-18-resuelto.md) |
| [10/12/2024](<03-finales/recopilatorio/2024/final 10-12-24.txt>) | V/F: complejidad · Desarrollo: transacciones, grafos · Práctica: LEFT JOIN de Persona, trigger contra ciclos | [Resuelto](03-finales/resueltos/Final-2024-12-10-resuelto.md) |
| [17/12/2024](<03-finales/recopilatorio/2024/final 17-12-24.JPG>) | V/F: plan de ejecución, aislamiento · Desarrollo: índices · Práctica: laboratorios (multiple choice) y trigger de restricción | [Resuelto](03-finales/resueltos/Final-2024-12-17-resuelto.md) |
| [Marzo 2022](03-finales/enunciados/Final-2022-03-Marzo-pag1.jpg) | V/F: cambiar el aislamiento dentro de un SP, Heapsort vs burbuja · Desarrollo: cuándo conviene hashing, grafo irrestricto · Práctica: deadlock con SERIALIZABLE | [Resuelto](03-finales/resueltos/Final-2022-03-Marzo-resuelto.md) |

### Recopilatorio de finales (2017–2026)

Enunciados de finales anteriores, ordenados por año en [`03-finales/recopilatorio/`](03-finales/recopilatorio/). Las mesas de 2025 y 2026 y su procedencia figuran en el [índice de fuentes](06-fuentes-actualizacion/README.md). Los archivos `.url` enlazan a hilos del foro UTNianos con enunciados y resoluciones aportadas por estudiantes.

| Año | Finales |
|---|---|
| 2017 | 25/07 ([UTNianos](https://www.utnianos.com.ar/foro/tema-aporte-final-gestion-de-datos-25-07-2017)) |
| 2018 | [12/03](03-finales/recopilatorio/2018/2018-Final_12_de_Marzo.pdf) · [17/07](03-finales/recopilatorio/2018/2018-Final_17_de_Julio.pdf) |
| 2019 | [12/02](03-finales/recopilatorio/2019/2019-Final_12_de_Febrero.pdf) · [26/02](03-finales/recopilatorio/2019/2019-Final_26_de_Febrero.pdf) · [25/09](03-finales/recopilatorio/2019/2019-Final_25_de_Septiembre.pdf) · [04/12](03-finales/recopilatorio/2019/2019-Final_4_de_Diciembre.pdf) |
| 2020 | [26/02](<03-finales/recopilatorio/2020/Final GDD 26-02-2020.jpeg>) · 13/10 ([UTNianos](https://www.utnianos.com.ar/foro/tema-aporte-final-gdd-13-10-2020)) · 21/12, dos temas ([UTNianos](https://www.utnianos.com.ar/foro/tema-aporte-final-gdd-21-12-2020)) |
| 2021 | [10/03](03-finales/recopilatorio/2021/final-GDD-10-3-2021.pdf) · [22/06](<03-finales/recopilatorio/2021/Final GDD 22 6 2021 Enunciado.pdf>) · [02/08](03-finales/recopilatorio/2021/final-GDD-2-8-2021.pdf) · [23/09](03-finales/recopilatorio/2021/final-GDD-23-9-2021.pdf) |
| 2023 y anteriores | [Finales GDD.docx](<03-finales/recopilatorio/2023-y-anteriores/Finales GDD.docx>) (recopilación de enunciados) · [Finales Teoria.docx](<03-finales/recopilatorio/2023-y-anteriores/Finales Teoria.docx>) · [QUERYS PRACTICAS.sql](<03-finales/recopilatorio/2023-y-anteriores/QUERYS PRACTICAS.sql>) · [algunos practicos resueltos.txt](<03-finales/recopilatorio/2023-y-anteriores/algunos practicos resueltos.txt>) · [hilo de finales resueltos en UTNianos](https://www.utnianos.com.ar/foro/tema-gdd-finales-resueltos) |
| 2024 | [20/02](03-finales/recopilatorio/2024/20-02-24.jpg) · [27/02](<03-finales/recopilatorio/2024/final 27-02-24.txt>) (de memoria) · [05/03](03-finales/recopilatorio/2024/05-03-24.jpg) · [especial de abril](03-finales/recopilatorio/2024/final-especial-abri-24l.jpg) · [23/07](03-finales/recopilatorio/2024/final-23-07-24.jpg) · [30/07](<03-finales/recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) ([respuestas de la cátedra](<03-finales/recopilatorio/2024/FINAL 30-07-24/resolucionCatedra.txt>)) · [18/10](03-finales/recopilatorio/2024/final-18-10-24.jpg) · [03/12](<03-finales/recopilatorio/2024/final 03-12-24.jpg>) · [10/12](<03-finales/recopilatorio/2024/final 10-12-24.txt>) (de memoria) · [17/12](<03-finales/recopilatorio/2024/final 17-12-24.JPG>) |

**Material de teoría del recopilatorio** ([`02-resumenes-teoria/recopilatorio/`](02-resumenes-teoria/recopilatorio/)):

- [Resumen GGDD.pdf](<02-resumenes-teoria/recopilatorio/Resumen GGDD.pdf>): resumen completo de la materia (86 págs.), desde la información de la cátedra.
- [Resumen Aislamientos.pdf](<02-resumenes-teoria/recopilatorio/Resumen Aislamientos.pdf>): tipos de bloqueo y niveles de aislamiento (3 págs.).
- [Teóricas GDD.pdf](<02-resumenes-teoria/recopilatorio/Teóricas GDD.pdf>): preguntas teóricas de finales con su respuesta desarrollada (19 págs.).
- [VF y desarrollables reinosa para ctrl_f (1).pdf](<02-resumenes-teoria/recopilatorio/VF y desarrollables reinosa para ctrl_f (1).pdf>): V/F y preguntas para desarrollar, ya verificados, pensados para buscar con Ctrl+F (33 págs.).
- [[teoria]-respuestas-vof-desarrollo.py](<02-resumenes-teoria/recopilatorio/[teoria]-respuestas-vof-desarrollo.py>): banco de V/F y preguntas para desarrollar de parciales y finales, con la respuesta de cada una (texto plano con extensión `.py`).

---

## Guía de ejercicios

Archivo: [`04-guia-ejercicios/Guia-resuelta-SQL-y-TSQL.sql`](04-guia-ejercicios/Guia-resuelta-SQL-y-TSQL.sql). Cada ejercicio trae el enunciado, la solución y las pruebas.

### SQL

| N° | Qué pide | Patrón clave |
|---|---|---|
| 1 | Clientes con límite de crédito ≥ 1000 | WHERE y ORDER BY |
| 2 | Artículos vendidos en 2012, ordenados por cantidad | JOIN de 3 tablas, ORDER BY SUM |
| 3 | Stock total por producto | GROUP BY |
| 4 | Componentes de cada artículo con stock promedio > 100 | LEFT JOIN, HAVING AVG |
| 5 | Egresos de 2012 mayores que los de 2011 | Subconsulta correlacionada en HAVING (+ ISNULL) |
| 6 | Rubros con stock mayor que el de un artículo dado | Filtrar en WHERE o en HAVING |
| 7 | Precio máximo, mínimo y diferencia porcentual | MAX, MIN y CAST |
| 8 | Artículos con stock en todos los depósitos | HAVING COUNT(DISTINCT) = (SELECT COUNT(*)) |
| 9 | Jefe, empleado y depósitos asignados | Autorreferencia, subconsultas en el SELECT |
| 10 | 10 más vendidos y 10 menos vendidos, con su mejor cliente | TOP en IN, TOP 1 correlacionado |
| 11 | Familias con ventas > 20000 en 2012 | COUNT DISTINCT, HAVING con subconsulta |
| 12 | Estadística por producto con operaciones en 2012 | EXISTS, ISNULL |
| 13 | Productos compuestos por más de 2 componentes | Autojoin de Producto con Composicion |
| 14 | Estadística de todos los clientes en el último año, sin NULL | LEFT JOIN con filtro en el ON |
| 15 | Pares de productos vendidos juntos más de 500 veces | Autojoin de Item_Factura con a > b |
| 16 | Clientes con ventas < 1/3 del producto más vendido | TOP 1 con desempate |
| 17 | Ventas por período YYYYMM y comparación con el año anterior | Formato de fecha, subconsulta del mismo mes |
| 18 | Estadística por rubro: primer y segundo producto más vendido | TOP 1 con NOT IN (TOP 1) |

### T-SQL

| N° | Qué pide | Objeto |
|---|---|---|
| 1 | Porcentaje de ocupación de un depósito | Función escalar |
| 2 | Stock vendido desde una fecha | Función escalar |
| 3 | Un único gerente general | SP con OUTPUT |
| 4 | Actualizar comisiones y devolver el mejor vendedor | SP con OUTPUT |
| 5 | Cargar una tabla de hechos (Fact_table) | SP (Data Warehouse) |
| 6 | Unificar en el combo los componentes facturados | SP con cursor |
| 7 | Completar la tabla de ventas entre dos fechas | SP con cursor |
| 8 | Diferencias de precio de productos compuestos | Función recursiva + SP |
| 9 | Mover el stock de los componentes al modificar un ítem | Trigger INSTEAD OF UPDATE |
| 10 | Borrar un artículo solo si no tiene stock | Trigger INSTEAD OF DELETE |
| 11 | Empleados a cargo, directos e indirectos | Función recursiva |
| 12 | Un producto no puede componerse a sí mismo | Trigger |
| 13 | Salario del jefe ≤ 20 % de los salarios de sus empleados | Función recursiva + trigger |

---

## Parciales

### [`05-parciales/Parciales-SQL-resueltos.sql`](05-parciales/Parciales-SQL-resueltos.sql)

- Clientes que compraron en 2 años consecutivos (1/7/2023)
- Productos "Populares" o "Sin interés" de 2012, sin subselects en el FROM (25/6/2024, turno mañana)
- Estadística por año y familia con productos compuestos (4/7/2023)
- Los 5 más vendidos y los 5 menos vendidos de 2012, comparados con 2011
- Depósitos: productos compuestos y no compuestos con stock (25/6, turno noche)
- Productos sin stock en un depósito y con stock sobre el punto de reposición en otro (25/6, turno mañana)
- Clientes que compraron de todos los rubros
- Zonas con 3 o más depósitos
- Los 10 clientes que más compraron, atendidos por 3 vendedores
- Estadística por año y envase, con porcentaje
- Estadística por rubro y trimestre, sin productos compuestos

### [`05-parciales/Parciales-TSQL-resueltos.sql`](05-parciales/Parciales-TSQL-resueltos.sql)

- Precio de ítem distinto al de PRODUCTO, con registro de errores (19/11/2022)
- Mayor cantidad de días consecutivos con ventas de un producto, con función recursiva (25/6/2024)
- Cupones de descuento o de regalo según rubros comprados (triggers)
- Control de precios en un contexto inflacionario
- Integridad referencial de `fact_vendedor` sin FK
- Tabla PRODUCTOS_VENDIDOS siempre consistente (1/7/2023)
- Depuración de duplicados al perder la PK de Item_Factura (8/7/2023)
- Componentes que no pueden venderse solos

---

## Modelo de datos de la cátedra

La guía y los parciales usan siempre el mismo modelo (PK en negrita):

| Tabla | Columnas principales |
|---|---|
| Cliente | **clie_codigo**, clie_razon_social, clie_domicilio, clie_limite_credito, clie_vendedor |
| Factura | **fact_tipo, fact_sucursal, fact_numero**, fact_fecha, fact_cliente, fact_vendedor, fact_total |
| Item_Factura | **item_tipo, item_sucursal, item_numero, item_producto**, item_cantidad, item_precio |
| Producto | **prod_codigo**, prod_detalle, prod_precio, prod_familia, prod_rubro, prod_envase |
| Composicion | **comp_producto, comp_componente**, comp_cantidad |
| STOCK | **stoc_producto, stoc_deposito**, stoc_cantidad, stoc_punto_reposicion, stoc_stock_maximo |
| DEPOSITO | **depo_codigo**, depo_domicilio, depo_encargado, depo_zona |
| Empleado | **empl_codigo**, empl_nombre, empl_apellido, empl_nacimiento, empl_ingreso, empl_salario, empl_comision, empl_jefe, empl_departamento |
| Familia / Rubro / Envases / Zona / Departamento | Código y detalle |

```sql
-- Factura con sus ítems: la PK de Factura tiene TRES campos
FROM Factura f
JOIN Item_Factura i ON i.item_tipo = f.fact_tipo
                   AND i.item_sucursal = f.fact_sucursal
                   AND i.item_numero = f.fact_numero
```

---

## Errores corregidos en las soluciones originales

Los archivos `.sql` de las carpetas `04` y `05` se subieron **tal cual llegaron**. El resumen unificado incluye las versiones corregidas de estos casos:

| Ejercicio | Error | Corrección |
|---|---|---|
| Guía SQL 5 | Sin `ISNULL`, un producto sin ventas en 2011 queda afuera | `HAVING SUM(...) > ISNULL((subconsulta), 0)` |
| Guía SQL 17 | `CONCAT(YEAR, MONTH)` da 20125 en lugar de 201205 | `CONVERT(char(6), fecha, 112)` |
| Guía T-SQL 12 | Solo controla el nivel directo y solo el INSERT | Función recursiva + trigger AFTER INSERT, UPDATE |
| Parcial: trimestres por rubro | Arma trimestres de 4 meses y no excluye los productos compuestos | `DATEPART(QUARTER, ...)` + `NOT IN (SELECT comp_producto ...)` |
| Parcial: 3 vendedores distintos | `HAVING COUNT(DISTINCT fact_vendedor) >= 1` no filtra nada | `>= 3` |
| Parcial: clientes en 2 años consecutivos | El filtro en el WHERE recorta los rubros y facturas que se cuentan | La condición va en un EXISTS |
| Parcial: PRODUCTOS_VENDIDOS | No contempla DELETE y en un UPDATE no resta lo viejo | Recalcular los períodos afectados (inserted ∪ deleted) |
| Parcial: fact_vendedor sin FK | Solo controla Factura | También un trigger en Empleado (DELETE, UPDATE) |
| General | JOIN por claves concatenadas (`a+b+c = x+y+z`) | Comparar campo a campo |

También se marcan las diferencias entre los resúmenes y la teoría estándar. Por ejemplo, Selection Sort figura como estable en los resúmenes, pero la versión clásica no lo es.

---

## Plan de estudio sugerido

> El plan detallado de 8 días está en [`PLAN-DE-ESTUDIO.md`](PLAN-DE-ESTUDIO.md). Lo que sigue es el orden general.

1. **Teoría (secciones 1 a 10 del resumen):** leer cada unidad y practicar con el banco de V/F (sección 17) tapando la columna de respuestas.
2. **Desarrollo:** escribir de memoria 3 o 4 respuestas de la sección 18 en menos de 20 renglones y compararlas con el modelo.
3. **SQL:** estudiar las reglas y patrones (sección 12), hacer la guía SQL 1 a 18 sin mirar la solución y revisar las consultas resueltas y sus trampas (sección 13).
4. **Multiple choice y concurrencia:** resolver las secciones 14 y 15 justificando cada opción.
5. **T-SQL:** repasar las plantillas y los ejercicios de la sección 16, más los de los parciales.
6. **Simulacro:** resolver los finales de diciembre y julio de 2026 con las fotos y los tiempos del [plan de estudio](PLAN-DE-ESTUDIO.md). Corregirlos con la sección 21 del resumen.
7. **El día anterior:** solo el machete (sección 19).

---

## Notas

- **Motor:** todas las soluciones son para **SQL Server (T-SQL)**.
- `GDD-Teoria.pdf` se subió una sola vez: el material original traía dos copias idénticas.
- La guía resuelta llegó en ASCII y **perdió los acentos y las eñes** de los comentarios ("c digo" es "código"). El código SQL no se ve afectado.
- El final de marzo 2022 solo tiene la primera página: falta el ejercicio 3.b.
- Las consultas del resumen unificado se probaron con datos de ejemplo en SQLite, adaptando la sintaxis. El código T-SQL se revisó a mano.
