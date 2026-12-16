# Final de Gestión de Datos — Marzo 2022 (resuelto)

Enunciado: [`../enunciados/Final-2022-03-Marzo-pag1.jpg`](../enunciados/Final-2022-03-Marzo-pag1.jpg). Solo está la primera página: no se ven las opciones de 3.a ni el enunciado de 3.b.

**Condiciones:** para aprobar hacen falta 6 puntos y al menos un ejercicio práctico correcto.
**Puntaje:** 1.a y 1.b: +1 si la respuesta es correcta, −1 si es incorrecta · 2.a, 2.b, 3.a y 3.b: 2 puntos cada uno.

---

## 1. Verdadero o Falso

### 1.a) En un stored procedure, dentro de una transacción no se puede cambiar el nivel de aislamiento.

**Falso.** En SQL Server, `SET TRANSACTION ISOLATION LEVEL` se puede ejecutar en cualquier momento de una transacción, también dentro de un SP:

- Lo que se lee después del cambio queda protegido con las reglas del nivel nuevo; lo leído antes mantiene las del nivel anterior.
- La única excepción es pasar a SNAPSHOT a mitad de una transacción iniciada con otro nivel: falla y hace rollback.
- Si el nivel se cambia dentro de un SP, al terminar el SP la sesión vuelve al nivel que tenía antes.

Fuente: documentación de Microsoft sobre `SET TRANSACTION ISOLATION LEVEL`.

### 1.b) El método Heapsort siempre es más rápido que el método de la burbuja para ordenar un conjunto de datos desordenados.

**Falso.** El "siempre" lo hace falso.

- Heapsort es O(n log n) en todos los casos.
- Burbuja es O(n²) en el caso promedio y en el peor, pero O(n) en el mejor caso: datos ya ordenados o casi ordenados, cuando se corta al no haber intercambios.

Con un conjunto casi ordenado, o con muy pocos elementos, burbuja puede terminar antes. En el caso promedio, Heapsort es mucho más rápido.

---

## 2. Desarrollo (máximo 20 renglones)

### 2.a) Indique en qué casos el método de hashing sería mejor que el de árbol B para la creación de índices.

Hashing es mejor cuando las consultas son **por igualdad sobre una clave única**, por ejemplo `WHERE id = 40` o la búsqueda de un cliente por su código:

- La función de hash lleva directo a la posición con una sola lectura (n + 1 en el peor caso con chaining).
- El árbol B, en cambio, recorre de la raíz a la hoja: log n lecturas.

Además conviene si:

- La cantidad de claves es conocida y estable, para dimensionar bien la tabla (un primo mayor que la cantidad de claves) y tener pocas colisiones.
- La función de hash dispersa bien.
- **No** hacen falta búsquedas por rango (BETWEEN, mayor, menor), ordenamientos (ORDER BY) ni manejar claves muy repetidas. En esos casos el árbol B+ es superior, porque mantiene las claves ordenadas y enlaza las hojas.

### 2.b) Indique dos ejemplos donde sería necesario el uso de un grafo irrestricto para modelar una solución.

Un grafo irrestricto no impone restricciones a la relación que modela: puede ser reflexiva (bucles), simétrica (ida y vuelta) y tener ciclos.

1. **Red de calles o rutas entre ciudades:** hay calles de doble mano (simetría), recorridos que vuelven al punto de partida (ciclos) y varias rutas entre dos puntos.
2. **Red social:** las amistades son mutuas, hay ciclos de contactos y un usuario puede relacionarse consigo mismo (por ejemplo, una mención propia).

Otros ejemplos válidos: una red de computadoras, las rutas aéreas entre aeropuertos o los estados de un trámite que puede volver a un estado anterior. Un grafo restricto, como un árbol, no alcanza para ninguno de estos casos.

---

## 3. Parte práctica

### 3.a) Bloqueos en SQL Server con SERIALIZABLE

**Datos:** en este motor las lecturas toman bloqueos **compartidos**, cualquiera sea el nivel de aislamiento. La tabla `STOCK(id int PK, id_producto int FK, cantidad int)` tiene una sola fila: (1, 1, 100). Las transacciones A y B ejecutan en paralelo la instrucción de cada tiempo.

| Tiempo | Transacción A | Transacción B | Bloqueos sobre la fila |
|---|---|---|---|
| 0 | SET TRANSACTION ISOLATION LEVEL SERIALIZABLE | SET TRANSACTION ISOLATION LEVEL SERIALIZABLE | — |
| 1 | BEGIN TRANSACTION | BEGIN TRANSACTION | — |
| 2 | SELECT * FROM STOCK WHERE id_producto = 1 | SELECT * FROM STOCK WHERE id_producto = 1 | A: **S**, B: **S**. Son compatibles; las dos leen 100 y, por SERIALIZABLE, mantienen el bloqueo S (de rango) hasta el final |
| 3 | UPDATE STOCK SET cantidad = cantidad - 1 WHERE id_producto = 1 | UPDATE STOCK SET cantidad = cantidad - 1 WHERE id_producto = 1 | A pide **X** y espera el S de B; B pide **X** y espera el S de A |
| 4 | COMMIT | ROLLBACK | No llegan a ejecutarse: las transacciones están trabadas |

**Resultado: deadlock en el tiempo 3.** Cada transacción espera que la otra libere su bloqueo compartido, y ninguna puede avanzar. SQL Server detecta el abrazo mortal, elige una **víctima** y le hace ROLLBACK automático (error 1205). La otra transacción continúa.

- **Si la víctima es B:** el UPDATE de A se completa (cantidad = 99) y A hace COMMIT. **La cantidad final es 99.** El ROLLBACK de B no tiene efecto, porque su transacción ya fue deshecha.
- **Si la víctima es A:** el UPDATE de B se completa (99, sin confirmar) y luego B hace ROLLBACK. **La cantidad final es 100.** El COMMIT de A da error, porque no hay una transacción abierta.

**Afirmaciones típicas** (en la foto no se ven las opciones):

| Afirmación | ¿Correcta? | Por qué |
|---|---|---|
| Se produce un deadlock | **Sí** | Por los bloqueos S mantenidos y los X pedidos en el tiempo 3 |
| El motor aborta una de las transacciones | **Sí** | Elige una víctima y le hace rollback |
| Las dos actualizan y la cantidad queda en 98 | No | Una de las dos es abortada |
| B espera a que A termine y después actualiza | No | Eso pasaría con READ COMMITTED, donde el S se libera al terminar la lectura |
| La cantidad final es 99 sí o sí | No | Depende de qué transacción sea la víctima |

**La misma secuencia con READ COMMITTED:** los bloqueos S se liberan apenas termina cada SELECT. En el tiempo 3, A toma X y deja 99; B queda esperando. Cuando A hace COMMIT, el UPDATE de B se aplica sobre 99 y deja 98, pero después B hace ROLLBACK, así que **queda 99**. En este caso no hay deadlock: solo una espera.

### 3.b)

No figura en la foto (está en la página 2). Para practicar este tipo de ejercicio, ver los capítulos de [SQL](../../01-resumen-unificado/Resumen-final-GDD.md#1-sql-y-consultas) y [concurrencia](../../01-resumen-unificado/Resumen-final-GDD.md#2-transacciones-y-concurrencia).
