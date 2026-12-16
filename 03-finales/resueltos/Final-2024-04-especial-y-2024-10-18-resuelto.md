# Finales de Gestión de Datos — Abril 2024 (especial) y 18/10/2024 (resueltos)

Los dos finales tienen **la misma parte práctica** (modelo Persona). Cambian los V/F y las preguntas de desarrollo.

**Enunciados:** [`final-especial-abri-24l.jpg`](../recopilatorio/2024/final-especial-abri-24l.jpg) · [`final-18-10-24.jpg`](../recopilatorio/2024/final-18-10-24.jpg)

## Práctica común (modelo Persona)

`Persona(id PK, fecha_nacimiento, apellido, nombre, su_padre_es FK → Persona.id)`. Es una **autorreferencia**: cada persona apunta a su padre.

### 3.a) Personas con sus abuelos paternos (nombre y apellido de la persona y del abuelo)

El abuelo paterno es el padre del padre. Hay que usar la tabla **tres veces**:

```sql
-- Motor: SQL Server
SELECT p.nombre  AS nombre_persona,  p.apellido AS apellido_persona,
       a.nombre  AS nombre_abuelo,   a.apellido AS apellido_abuelo
FROM Persona p
JOIN Persona pa ON p.su_padre_es  = pa.id   -- el padre
JOIN Persona a  ON pa.su_padre_es = a.id;   -- el padre del padre
```

Con INNER JOIN salen solo las personas que tienen abuelo paterno cargado, que es lo que pide la consigna. Si se quisiera listar a todas, aunque no tengan abuelo, habría que usar LEFT JOIN en los dos joins.

### 3.b) Padres y cuántos hijos tienen (nombre y apellido del padre)

```sql
-- Motor: SQL Server
SELECT pa.nombre, pa.apellido, COUNT(*) AS cantidad_hijos
FROM Persona pa
JOIN Persona h ON h.su_padre_es = pa.id
GROUP BY pa.id, pa.nombre, pa.apellido;
```

Se agrupa también por `pa.id`, para no mezclar dos padres con el mismo nombre y apellido. El INNER JOIN deja solo a quienes tienen al menos un hijo, es decir, a los que son padres.

**Verificado en SQLite:** con Abu → Papa y Tío, y Papa → Hijo e Hija, la 3.a devuelve (Hijo, Abu) y (Hija, Abu), y la 3.b devuelve (Abu, 2) y (Papa, 2).

## Abril 2024 (especial): teoría

**1.a) Toda consulta que utilice al menos una función de grupo debe ir acompañada de GROUP BY.**
**Falso.** `SELECT COUNT(*) FROM Persona` no tiene GROUP BY y toma toda la tabla como un solo grupo. El GROUP BY solo es obligatorio si en el SELECT hay columnas sin agregar.

**1.b) La reexpresión de caracteres al aplicar Huffman implica la disminución de 8 bits para la expresión de todos los caracteres.**
**Falso.** Huffman asigna códigos de **longitud variable**: los caracteres frecuentes quedan con menos bits, pero los poco frecuentes pueden tener códigos largos, incluso de más de 8 bits. Lo que disminuye es el tamaño total del archivo, no el de cada caracter.

**2.a) Concepto de JOIN, tipos y ejemplos.** El JOIN combina filas de dos o más tablas a partir de una condición (generalmente PK = FK).

| Tipo | Qué devuelve | Ejemplo |
|---|---|---|
| INNER JOIN | Solo las filas con pareja en ambas tablas | Personas con su padre cargado |
| LEFT (OUTER) JOIN | Todas las de la izquierda; las de la derecha, si existen (si no, NULL) | Todas las personas, tengan o no padre |
| RIGHT (OUTER) JOIN | Todas las de la derecha; las de la izquierda, si existen | Todos los feriados, tengan o no alojamientos |
| FULL (OUTER) JOIN | Todas las filas de ambas tablas, con NULL donde no hay pareja | Comparar dos listas de clientes |
| CROSS JOIN (o FROM t1, t2 sin condición) | Producto cartesiano: todas las combinaciones (n × m filas). Con una tabla vacía, da vacío | Todos los talles × todos los colores |
| SELF JOIN | Una tabla unida consigo misma, con alias | Persona con su padre (3.a) |

**2.b) Tres algoritmos de ordenamiento.** Ver [métodos de ordenamiento](../../01-resumen-unificado/Resumen-final-GDD.md#métodos-de-ordenamiento) en el resumen.

- **Burbuja:** compara adyacentes e intercambia. O(n²), O(n) si ya está ordenado; estable e in situ.
- **Quick sort:** pivot y recursión. O(n log n) en promedio y O(n²) en el peor caso; no estable, in situ.
- **Heap sort:** montículo sobre un árbol binario. O(n log n) siempre; no estable, in situ.

## 18/10/2024: teoría

**1.a) Las funciones de hashing no poseen funciones inversas.**
**Verdadero.** A partir de la posición (el hash) no se puede recuperar la clave original.

**1.b) Un constraint de tipo CHECK siempre puede ser reemplazado por un trigger.**
**Verdadero.** Ver el final 05/03/2024, 1.a.

**2.a) Transaccionalidad, aislamiento y bloqueos en una base de datos relacional.**

- **Transacción:** unidad lógica de trabajo (BEGIN TRAN … COMMIT o ROLLBACK) que cumple ACID.
- **Aislamiento:** niveles READ UNCOMMITTED, READ COMMITTED (por defecto), REPEATABLE READ y SERIALIZABLE. Cada uno evita más anomalías (lectura sucia, no repetible, fantasma) a costa de más bloqueos.
- **Bloqueos:** compartidos (S) para leer, compatibles entre sí; exclusivos (X) para escribir, incompatibles con todo y mantenidos hasta el fin de la transacción; de actualización (U). Su granularidad puede ser fila, página o tabla.
- **Deadlock:** dos transacciones se esperan mutuamente; el motor elige una víctima y le hace rollback.

Ver [transacciones y concurrencia](../../01-resumen-unificado/Resumen-final-GDD.md#2-transacciones-y-concurrencia) en el resumen.

**2.b) Modelo estrella para un Data Warehouse.**

- Una **tabla de hechos** central con las **métricas** numéricas (cantidad, monto). Su PK está compuesta por las FK a las dimensiones.
- Varias **tablas de dimensiones** (tiempo, producto, cliente, zona) con los atributos descriptivos. Cada dimensión es **una sola tabla desnormalizada**.
- Permite consultas rápidas, con pocos joins, para analizar los hechos por cualquier combinación de dimensiones.
- Si alguna dimensión se normaliza en varias tablas, pasa a ser un **copo de nieve**.
- Se carga con un proceso **ETL** (extraer, transformar, cargar).
