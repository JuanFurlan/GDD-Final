# Final de Gestión de Datos — 10/12/2024 (resuelto)

**Enunciado:** [`../recopilatorio/2024/final 10-12-24.txt`](<../recopilatorio/2024/final 10-12-24.txt>). Lo reconstruyó de memoria un alumno y falta uno de los V/F.

## 1. Verdadero o Falso

**La complejidad computacional de los métodos de ordenamiento depende del espacio ocupado por las estructuras que se usan.**

**Falso.** La complejidad **computacional** mide la cantidad de operaciones en función de la cantidad de elementos (n) y de cómo vienen ordenados. El espacio que ocupan las estructuras es la complejidad **espacial**, que es otra medida. Por ejemplo, merge sort usa memoria extra proporcional a n y heap sort es in situ, y sin embargo los dos son O(n log n).

## 2. Desarrollo

**2.a) Describir transaccionalidad, aislamiento y bloqueos.** Ver la [respuesta del 18/10/2024](Final-2024-04-especial-y-2024-10-18-resuelto.md) y el [capítulo de concurrencia](../../01-resumen-unificado/Resumen-final-GDD.md#2-transacciones-y-concurrencia).

**2.b) Definir grafos, su clasificación y su representación computacional.** Ver el [capítulo de grafos](../../01-resumen-unificado/Resumen-final-GDD.md#5-grafos) y sus [desarrollos 4 y 5](../../01-resumen-unificado/Resumen-final-GDD.md#desarrollos-de-grafos):

- **Definición:** G = (V, A), un modelo abstracto en el que los vértices son los elementos y las aristas, sus relaciones.
- **Clasificación:** dirigidos o no dirigidos; restrictos, equivalentes o irrestrictos.
- **Representación estática:** matriz de adyacencia o de incidencia. Es rápida y conviene en grafos chicos o densos.
- **Representación dinámica:** lista de adyacencia, grado fijo o Pfaltz. Conviene en grafos grandes, dispersos o que cambian mucho.

## 3. Práctica (modelo Persona: `id`, `nombre`, `su_padre_es` → `Persona.id`)

### 3.1) Explicar qué devuelve la consulta

```sql
SELECT a.nombre, b.nombre, c.nombre
FROM persona c
LEFT JOIN persona b ON c.su_padre_es = b.id
LEFT JOIN persona a ON b.su_padre_es = a.id
```

Devuelve **una fila por cada persona** de la tabla (c). En cada fila aparecen el nombre de su **abuelo paterno** (a), el de su **padre** (b) y el **propio** (c), en ese orden.

- Por ser LEFT JOIN, no se pierde ninguna persona.
- Si alguien no tiene padre cargado, b y a vienen en NULL.
- Si tiene padre pero no abuelo, solo a viene en NULL.

**Verificado:** para Abu (sin padre) → Papa → Hijo, devuelve (NULL, NULL, Abu), (NULL, Abu, Papa) y (Abu, Papa, Hijo).

### 3.2) Codificar la restricción de que no haya relaciones cíclicas entre padres e hijos

La consigna pide que una persona no pueda ser su propio ancestro. Por ejemplo, si A es padre de B y B es padre de C, C no puede ser padre de A. Como la profundidad es desconocida, hay que **recorrer la cadena de ancestros**. Va en un **trigger** para que valga para cualquier aplicación y para inserciones de varias filas.

```sql
-- Motor: SQL Server
-- ¿Poner a @padre como padre de @id genera un ciclo?
-- Hay ciclo si, subiendo desde @padre por su_padre_es, se llega a @id.
CREATE FUNCTION dbo.fx_genera_ciclo (@id int, @padre int)
RETURNS bit
AS
BEGIN
    DECLARE @actual int = @padre, @pasos int = 0;
    WHILE @actual IS NOT NULL AND @pasos < 10000
    BEGIN
        IF @actual = @id RETURN 1;
        SET @actual = (SELECT su_padre_es FROM Persona WHERE id = @actual);  -- NULL si no hay más
        SET @pasos = @pasos + 1;
    END
    RETURN 0;
END
GO

CREATE TRIGGER tr_persona_sin_ciclos ON Persona
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i
               WHERE i.su_padre_es IS NOT NULL
                 AND dbo.fx_genera_ciclo(i.id, i.su_padre_es) = 1)
    BEGIN
        RAISERROR('La relación padre-hijo generaría un ciclo', 16, 1);
        ROLLBACK TRANSACTION;
    END
END
```

- El caso más simple, ser padre de uno mismo, también lo cubre el trigger. Además, podría agregarse el constraint `CHECK (su_padre_es <> id)`.
- Se usa un bucle en lugar de recursión para no chocar con el límite de 32 niveles de anidamiento de SQL Server. El contador `@pasos` evita un loop infinito si ya hubiera datos corruptos.
- **Otra lectura del enunciado:** "A padre de B, B padre de C y a su vez A padre de C". Con una sola columna `su_padre_es`, C no puede tener dos padres (B y A), así que esa situación ya es imposible por estructura. La restricción con sentido es la de no tener ciclos.
