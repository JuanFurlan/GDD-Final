# Final de Gestión de Datos — Julio 2022 (resuelto)

Enunciado: [`../enunciados/Final-2022-07-Julio.jpg`](../enunciados/Final-2022-07-Julio.jpg)

**Condiciones:** para aprobar hacen falta 6 puntos y al menos un ejercicio práctico correcto. En los ejercicios con SQL o PL-SQL hay que aclarar el motor.
**Puntaje:** 1.a y 1.b: +1 si la respuesta es correcta, −1 si es incorrecta · 2.a, 2.b, 3.a y 3.b: 2 puntos cada uno.

---

## 1. Verdadero o Falso

### 1.a) Un barrido simétrico sobre un ABB (árbol binario de búsqueda) devuelve un conjunto ordenado de datos.

**Verdadero.** El barrido simétrico (inorden) recorre cada nodo en el orden izquierda, raíz, derecha (IRD). En un ABB, todas las claves del subárbol izquierdo de un nodo son menores que la del nodo y todas las del subárbol derecho son mayores. Por eso, en cada nodo se listan primero los menores, después el nodo y después los mayores: el resultado sale ordenado de menor a mayor.

### 1.b) El método de ordenamiento quick sort tiene siempre el mismo orden de complejidad, es decir, la complejidad computacional es constante.

**Falso.** La complejidad de quick sort depende del pivot y de cómo vengan los datos:

- **Caso promedio:** O(n log n), cuando el pivot queda cerca del medio y divide el vector en dos mitades parecidas.
- **Peor caso:** O(n²), cuando el pivot cae en un extremo (por ejemplo, con el vector ya ordenado o en orden inverso y el primer elemento como pivot).

No es constante: varía según la entrada.

---

## 2. Desarrollo (máximo 20 renglones)

### 2.a) Realice una comparación entre hashing y árbol B como método de acceso a datos.

Ambos son estructuras independientes de la tabla que guardan claves y punteros a los registros.

**Hashing** aplica una función a la clave y obtiene directamente la posición (acceso directo). Sin colisiones, resuelve una búsqueda por igualdad con una sola lectura. Sus problemas:

- Las colisiones, que obligan a usar re-hash, listas (chaining) o cubos.
- El tamaño de la tabla, que hay que dimensionar (un primo mayor que la cantidad de claves).
- Las bajas lógicas en el hashing estático.
- No conserva el orden de las claves: no sirve para búsquedas por rango ni para ORDER BY, y rinde mal con claves duplicadas.

**Árbol B** es un árbol m-ario balanceado (todas las hojas están en el mismo nivel) que minimiza las E/S a disco. Búsqueda, alta y baja son O(log n), con pocas lecturas gracias a su grado alto. Se reorganiza solo (split y fusión), admite claves duplicadas y mantiene las claves ordenadas. Su variante B+ enlaza las hojas, lo que permite resolver rangos y ORDER BY.

| Criterio | Hashing | Árbol B / B+ |
|---|---|---|
| Búsqueda puntual (=) | La más rápida | Buena, O(log n) |
| Búsqueda por rango | No sirve | Ideal (B+) |
| Claves duplicadas | Mal | Bien |
| Orden de las claves | Se pierde | Se mantiene |

**Conclusión:** hashing conviene para accesos puntuales por clave única; el árbol B o B+ es el más general y el que usan los motores por defecto.

### 2.b) Explique las propiedades ACID de una base de datos relacional.

Son las reglas que debe cumplir un motor para ser transaccional:

- **Atomicidad:** una transacción se ejecuta completa o no se ejecuta. Ante un error se vuelve al último estado seguro, como si nunca hubiera ocurrido.
- **Consistencia:** la base pasa de un estado consistente a otro, respetando las reglas de integridad (PK, FK, CHECK). Si algo quedaría inconsistente, no se ejecuta.
- **Aislamiento:** las transacciones concurrentes no se interfieren. El motor separa sesiones y aplica niveles de aislamiento (READ UNCOMMITTED, READ COMMITTED, REPEATABLE READ, SERIALIZABLE), que evitan lecturas sucias, no repetibles y fantasmas a costa de más bloqueos.
- **Durabilidad:** lo confirmado con COMMIT persiste aunque falle el sistema, gracias a los logs, los backups y el recovery.

**Ejemplo:** en una transferencia bancaria, el débito y el crédito se hacen los dos o ninguno (A); el saldo total no cambia (C); otro usuario no ve el dinero "en el aire" (I); y después del COMMIT la transferencia no se pierde (D).

---

## 3. Parte práctica

**Modelo de datos:**

- `Pais(IDPAIS integer, DETALLE varchar(20))`
- `Provincia(IDPCIA integer, IDPAIS integer, HABITANTES integer)`: un país tiene 0 o más provincias.
- `Ciudad(IDCIUDAD integer, IDPCIA integer, NOMBRE varchar(20))`: una provincia tiene 0 o más ciudades.

### 3.a) Sabiendo que la tabla País tiene más de 100 registros, escriba una consulta que retorne los 5 primeros países del alfabeto y los 5 últimos, con las 2 columnas de la tabla.

```sql
-- Motor: SQL Server
SELECT IDPAIS, DETALLE
FROM Pais
WHERE IDPAIS IN (SELECT TOP 5 IDPAIS FROM Pais ORDER BY DETALLE ASC)
   OR IDPAIS IN (SELECT TOP 5 IDPAIS FROM Pais ORDER BY DETALLE DESC)
ORDER BY DETALLE;
```

Alternativa con UNION. Cada TOP necesita su propio ORDER BY, así que va dentro de una tabla derivada:

```sql
-- Motor: SQL Server
SELECT * FROM (SELECT TOP 5 IDPAIS, DETALLE FROM Pais ORDER BY DETALLE ASC)  AS primeros
UNION ALL
SELECT * FROM (SELECT TOP 5 IDPAIS, DETALLE FROM Pais ORDER BY DETALLE DESC) AS ultimos
ORDER BY DETALLE;
```

**Trampa:** un ORDER BY suelto antes del UNION da error.

### 3.b) Determine cuál de las opciones coincide con el resultado de la consulta. Si no es ninguna, explique cuál sería el resultado.

```sql
select pa.IDPAIS, sum(pro.HABITANTES), count(*)
from pais pa, provincias pro
where pa.IDPAIS = pro.IDPAIS
group by pa.IDPAIS
```

| Opción | Filas | Columna 1 | Columna 2 | Columna 3 |
|---|---|---|---|---|
| A | 1 por país con al menos 1 ciudad | Idpais | Habitantes del país | Ciudades del país |
| B | 1 por país | Idpais | Habitantes del país | Provincias del país |
| C | 1 por país con al menos 1 provincia | Idpais | Habitantes de la provincia | Provincias del país |
| **D** | **1 por país con al menos 1 provincia** | **Idpais** | **Habitantes del país** | **Provincias del país** |

**Respuesta: D.**

- Las dos tablas en el FROM unidas en el WHERE equivalen a un **INNER JOIN**: solo quedan los países que tienen provincias.
- Antes de agrupar hay una fila por provincia. Al agrupar por país, `SUM(HABITANTES)` suma las provincias (los habitantes del país) y `COUNT(*)` cuenta filas, es decir, provincias.
- **A** es incorrecta porque Ciudad no participa en la consulta. **B**, porque los países sin provincias no aparecen. **C**, porque la suma es por país, no por provincia.
- **Detalle:** el modelo llama a la tabla `Provincia` y la consulta `provincias`. Tomado al pie de la letra, daría error de objeto inexistente.

**Verificación con datos de ejemplo:** el país 1 tiene dos provincias (100 y 50 habitantes), el país 2 una (10), el país 3 una con HABITANTES en NULL y el país 4 ninguna. El resultado es (1, 150, 2), (2, 10, 1), (3, NULL, 1): el país 4 no aparece.
