# Final de Gestión de Datos — 05/03/2024 (resuelto)

**Enunciado:** [`../recopilatorio/2024/05-03-24.jpg`](../recopilatorio/2024/05-03-24.jpg) · Es el **simulacro 1** del [plan de estudio](../../PLAN-DE-ESTUDIO.md).

**Condiciones:** para aprobar hacen falta 6 puntos y al menos un ejercicio práctico correcto.
**Puntaje:** 1.a y 1.b valen 1 punto (si está mal, resta 1); 2.a, 2.b, 3.a y 3.b valen 2 puntos cada uno.

## 1. Verdadero o Falso

### 1.a) La funcionalidad de un constraint de tipo CHECK siempre puede ser reemplazada por un trigger.

**Verdadero.** Un trigger (AFTER INSERT, UPDATE con ROLLBACK, o INSTEAD OF) puede evaluar cualquier condición que evalúe un CHECK, y además consultar otras tablas. Lo inverso no vale. El CHECK es preferible porque es declarativo y más eficiente, pero siempre se puede reemplazar.

### 1.b) Los niveles de aislamiento permiten que no se generen deadlocks.

**Falso.** Los niveles de aislamiento controlan qué anomalías de lectura se permiten (lectura sucia, no repetible, fantasma). No evitan los deadlocks:

- Las escrituras siempre toman bloqueo exclusivo hasta el fin de la transacción, en cualquier nivel.
- Los niveles más restrictivos, como REPEATABLE READ y SERIALIZABLE, mantienen más tiempo los bloqueos compartidos y **aumentan** la probabilidad de deadlock.
- El deadlock se evita accediendo a los recursos siempre en el mismo orden y con transacciones cortas. Cuando igual ocurre, el motor lo resuelve eligiendo una víctima.

## 2. Desarrollo

### 2.a) Comparar procesos OLTP vs OLAP en cuanto a su utilización y diseño de base de datos.

| | OLTP | OLAP |
|---|---|---|
| Utilización | Operación diaria: muchos usuarios operativos crean, actualizan y consultan registros individuales (facturar, cobrar) | Toma de decisiones: pocos usuarios de alto nivel (analistas, gerentes) analizan información global |
| Volumen por operación | Pocas filas, muchas transacciones cortas | Muchas filas por consulta, consultas complejas y agregadas |
| Diseño | Modelo relacional **normalizado** para evitar redundancia y anomalías de actualización; con ACID | Modelo **dimensional desnormalizado** (tabla de hechos y dimensiones, modelo estrella o copo de nieve), en un data warehouse o una base multidimensional |
| Datos | Actuales, detallados y volátiles (se actualizan todo el tiempo) | Históricos, integrados de varias fuentes, resumidos por dimensiones (el tiempo es una de ellas) y no volátiles (se cargan por bloques con ETL y solo se consultan) |
| Optimizado para | Inserciones y actualizaciones rápidas | Lecturas y agregaciones rápidas |
| Proporción | ~99 % de los sistemas | ~1 % de los sistemas |

OLAP duplica los datos de los sistemas OLTP para no afectar su performance, integrar fuentes heterogéneas, filtrar y ajustar los datos y guardar historia.

### 2.b) ¿Qué representa la sigla ACID? Desarrolle cada componente.

Ver la [respuesta modelo 3 del resumen](../../01-resumen-unificado/Resumen-final-GDD.md) (sección 18):

- **Atomicidad:** todo o nada.
- **Consistencia:** se pasa de un estado válido a otro, respetando las reglas de integridad.
- **Aislamiento:** las transacciones concurrentes no se interfieren; se regula con los niveles de aislamiento.
- **Durabilidad:** lo confirmado persiste aunque falle el sistema (logs, backup, recovery).

Conviene cerrar con el ejemplo de la transferencia bancaria.

## 3. Práctica

```sql
CREATE TABLE Numeros (numero int PRIMARY KEY)
EXECUTE pr_llena_tabla   -- la tabla queda con N registros, N > 4
```

### 3.a) Seleccionar la opción correcta

```sql
SELECT 1
FROM Numeros t1, Numeros t2
WHERE t1.numero < t2.numero
GROUP BY t1.numero, t2.numero
```

**Respuesta: e) La consulta devuelve Σ i (de i = 1 a N − 1) registros.**

- El producto cartesiano genera N × N pares. El WHERE deja solo los pares con t1 < t2: como `numero` es PK (todos distintos), son los pares no ordenados, N(N − 1)/2.
- El GROUP BY por (t1.numero, t2.numero) no colapsa nada, porque cada par es único. Queda una fila por par.
- N(N − 1)/2 = 1 + 2 + … + (N − 1) = Σ i. **Verificado** con N = 6: 15 filas.
- a) Falsa: devuelve una fila por par, no 1. b) y c) Falsas: no son N ni N − 1. d) Falsa: N² serían todos los pares, sin el filtro.

*(Si "al menos N registros" se toma como M ≥ N, la respuesta es Σ i hasta M − 1; la opción e sigue describiendo la forma del resultado.)*

### 3.b) Reescribir la consulta con una sola tabla en el FROM principal

```sql
SELECT MIN(t1.numero) AS Valor1, MAX(t2.numero) AS Valor2
FROM Numeros t1, Numeros t2
WHERE t1.numero > t2.numero
```

**Qué devuelve:**

- **Valor1** es el mínimo t1 que tiene algún número menor que él: el **segundo más chico**.
- **Valor2** es el máximo t2 que tiene algún número mayor que él: el **segundo más grande**.

```sql
-- Motor: SQL Server
SELECT MIN(n.numero) AS Valor1,
       (SELECT MAX(numero) FROM Numeros
        WHERE numero < (SELECT MAX(numero) FROM Numeros)) AS Valor2
FROM Numeros n
WHERE n.numero > (SELECT MIN(numero) FROM Numeros);
```

**Verificado:** con los valores {1, 3, 5, 7, 8, 10}, las dos consultas devuelven (3, 8).
