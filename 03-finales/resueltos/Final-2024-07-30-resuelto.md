# Final de Gestión de Datos — 30/07/2024 (resuelto)

**Enunciado:** [`../recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg`](<../recopilatorio/2024/FINAL 30-07-24/Final 30.07.24.jpg>) · Respuestas de la cátedra en la revisión: [`resolucionCatedra.txt`](<../recopilatorio/2024/FINAL 30-07-24/resolucionCatedra.txt>) · Es el **simulacro 2** del [plan de estudio](../../PLAN-DE-ESTUDIO.md).

**Puntaje:** 1.a y 1.b: +1 si está bien, −1 si está mal · 2.a, 2.b, 3.a y 3.b: 2 puntos cada uno. Los desarrollos piden "no más de una carilla".

## 1. Verdadero o Falso

### 1.a) Conviene, en términos de velocidad, buscar por una clave en una estructura de hash que en una estructura de árbol B+.

**Falso (respuesta de la cátedra).** Hashing es más rápido **solo en el caso ideal**: búsqueda por igualdad sobre una clave única, en una tabla bien dimensionada y sin colisiones. La afirmación es general y no se cumple siempre:

- Con colisiones, o con muchas claves duplicadas, el hash degrada: re-hash o listas largas.
- El árbol B+, con grado alto, llega a cualquier clave en muy pocas lecturas (O(log n)) y su rendimiento es estable.
- Si "buscar por una clave" incluye rangos o mayor/menor, el hash directamente no sirve.

### 1.b) El nivel de aislamiento REPEATABLE READ acepta lecturas fantasmas.

**Verdadero (cátedra).** REPEATABLE READ bloquea las filas ya leídas hasta el fin de la transacción (evita la lectura sucia y la no repetible), pero no bloquea el **rango**. Otra transacción puede insertar filas nuevas que cumplan el filtro, y al repetir la consulta aparecen. Solo SERIALIZABLE (o SNAPSHOT) evita los fantasmas.

## 2. Desarrollo

### 2.a) Explique y desarrolle 2 objetos de base de datos que puedan usarse para asegurar la integridad de datos.

Según la cátedra, se podía desarrollar cualquiera de estos: constraints (cuentan como uno solo), triggers, stored procedures o vistas con WITH CHECK OPTION. Lo más seguro es **constraints + triggers**:

- **Constraints:** restricciones declarativas que solo sirven para la integridad.
  - PRIMARY KEY: integridad de entidad (valor único y no nulo).
  - FOREIGN KEY: integridad referencial (el valor existe en la tabla referenciada o es NULL; se puede definir ON DELETE CASCADE o NO ACTION).
  - CHECK, UNIQUE, NOT NULL, DEFAULT y el tipo de dato: integridad semántica (dominio y reglas simples).
  - Se validan antes de modificar los datos y son la opción más eficiente.
- **Triggers:** código asociado a una tabla que se dispara ante INSERT, UPDATE o DELETE.
  - AFTER valida después de la operación y puede deshacerla con ROLLBACK; INSTEAD OF reemplaza la operación.
  - Usan las tablas `inserted` y `deleted`; la acción y el evento forman una sola transacción.
  - Implementan reglas que un constraint no puede expresar: consultar otras tablas, integridad entre bases de datos distintas, reglas de negocio complejas o auditoría.
  - Un CHECK siempre puede reemplazarse por un trigger, pero el trigger es más costoso.

### 2.b) Comparar procesos OLTP vs OLAP (DSS) en cuanto a su utilización de base de datos.

Ver la [respuesta del final 05/03/2024](Final-2024-03-05-resuelto.md) (2.a). DSS (Decision Support System) es otro nombre del procesamiento OLAP.

## 3. Práctica (modelo Pais, Provincia, Ciudad)

### 3.a) Cree los objetos necesarios para poder borrar una **Provincia** con un comando DELETE.

La palabra "Ciudad" está tachada y corregida a "Provincia" en el enunciado. Para borrar una provincia hay que borrar primero sus ciudades (FK Ciudad → Provincia). Según la cátedra, debía hacerse con un **trigger INSTEAD OF DELETE**:

- Tiene que funcionar con un `DELETE` común, por eso no sirve un SP.
- Tiene que soportar que el DELETE borre varias provincias a la vez.

```sql
-- Motor: SQL Server
CREATE TRIGGER tr_borrar_provincia ON Provincia
INSTEAD OF DELETE
AS
BEGIN
    -- 1) las ciudades de TODAS las provincias que se quieren borrar
    DELETE FROM Ciudad
    WHERE IDPCIA IN (SELECT IDPCIA FROM deleted);

    -- 2) las provincias (no vuelve a disparar el INSTEAD OF)
    DELETE FROM Provincia
    WHERE IDPCIA IN (SELECT IDPCIA FROM deleted);
END
```

**Alternativa:** definir la FK de Ciudad con `ON DELETE CASCADE`. Es válida, pero cambia la estructura de la tabla; la cátedra pidió el trigger.

### 3.b) Qué sucede con los procesos A y B en los tiempos t(i)

| t | Proceso A | Proceso B |
|---|---|---|
| 1 | BEGIN TRANSACTION | BEGIN TRANSACTION |
| 2 | INSERT INTO pais VALUES (1000, 'ARG') | SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED |
| 3 | INSERT INTO Provincia VALUES (1000, 1000, …) | INSERT INTO pais VALUES (1000, 'ARG') |
| 4 | COMMIT | COMMIT |

**Respuesta: E) Ninguna de las anteriores (cátedra).**

- **t2:** A inserta el país 1000 y toma un **bloqueo exclusivo** sobre esa clave hasta su COMMIT.
- **t3:** el INSERT de B necesita controlar la PK sobre la clave 1000, que está bloqueada por A. READ UNCOMMITTED solo cambia cómo se **leen** los datos: las escrituras siempre respetan los bloqueos exclusivos. Por eso **B queda esperando**. Mientras tanto, A inserta la provincia sin problemas.
- **t4:** A hace COMMIT y libera el bloqueo. El INSERT de B continúa, encuentra la clave 1000 ya confirmada y **falla por violación de PK**. El COMMIT de B no confirma ningún cambio.

**Resultado:** quedan registrados **el país y la provincia de A**, y B falla por error de PK. No hay interbloqueo.

- A) Falsa: B no ingresa el país.
- B) Falsa: A sí ingresa el país.
- C) Falsa: no hay interbloqueo y el país se registra.
- D) Falsa: el que falla por PK es B, no A, y la provincia sí se registra.
