# Final de Gestión de Datos — 17/12/2024 (resuelto)

**Enunciado:** [`../recopilatorio/2024/final 17-12-24.JPG`](<../recopilatorio/2024/final 17-12-24.JPG>). Los desarrollos piden un máximo de 15 renglones.

## 1. Verdadero o Falso

### 1.a) El análisis del plan de consulta permite detectar la operatoria interna desarrollada por un RDBMS para procesar la consulta.

**Verdadero.** El plan de ejecución muestra qué operaciones elige el optimizador: index seek o scan, table scan, tipo de join (nested loops, hash, merge), ordenamientos, costos estimados y filas. Sirve justamente para ver cómo el motor resuelve la consulta y para optimizarla, por ejemplo creando índices.

### 1.b) Colocar un nivel de aislamiento muy restrictivo garantiza que siempre se va a poder ejecutar y finalizar con éxito un procedimiento.

**Falso.** Un nivel muy restrictivo, como SERIALIZABLE, mantiene más bloqueos y por más tiempo. Eso aumenta las esperas, los timeouts y los **deadlocks**, en los que el motor aborta una transacción víctima. Además, un procedimiento puede fallar por otras causas: errores de datos o violaciones de constraints.

## 2. Desarrollo

### 2.a) ¿Por qué un índice con una clave numérica corta es más rápido que uno compuesto o con un string largo?

- **Comparar es más barato:** un entero se compara en una sola operación. Un string se compara carácter por carácter, considerando la intercalación (collation). En un índice compuesto, además, se comparan varias columnas.
- **Más claves por página:** con claves chicas, cada nodo del árbol B+ (una página de disco) guarda más claves. Así aumenta el grado del árbol, hay **menos niveles** y se necesitan **menos lecturas a disco** por búsqueda.
- **Menos espacio:** el índice ocupa menos, entra más en memoria (caché) y su mantenimiento (splits, actualizaciones) cuesta menos.
- **Índices secundarios:** en SQL Server, los índices no clustered guardan también la clave del índice clustered. Si esa clave es larga, agranda todos los índices de la tabla.

### 2.b) ¿En qué casos un índice puede generar una caída de performance mayor que la ventaja que aporta?

Un índice acelera las lecturas pero cuesta en escrituras y en espacio. Empeora la performance cuando:

- **La tabla tiene muchas escrituras** (INSERT, UPDATE, DELETE) y pocas lecturas por esa columna: cada cambio actualiza también el índice y produce splits.
- **Hay demasiados índices** sobre la misma tabla: se multiplica el costo de mantenerlos.
- **La columna tiene baja selectividad** (pocos valores distintos, como sexo o estado). El motor igual termina leyendo gran parte de la tabla, y los accesos por índice más la búsqueda de cada fila son más lentos que un table scan.
- **La tabla es chica:** un scan completo es más barato que recorrer el índice.
- **La consulta no puede usar el índice:** `LIKE '%texto'`, funciones sobre la columna (`YEAR(fecha) = 2024`) o un índice compuesto sin la primera columna en el filtro. Solo queda el costo de mantenerlo.
- **La columna del índice se actualiza constantemente.**

## 3. Práctica

**Modelo:** `dia(dia_id, dia_detalle)`, `Laboratorio(labo_id, labo_detalle)`, `materia(materia_id, materia_detalle)`, `Horario(labo_id, dia_id, turno, materia_id)`, con PK (labo_id, dia_id, turno). Hay 2 turnos (0 = mañana, 1 = tarde) y los 7 días están cargados.

### 3.a) ¿Qué pasa con la consulta de ocupación del laboratorio 401?

```sql
select d.dia_detalle dia_semana,
       isnull(m1.materia_detalle,'LIBRE') mañana,
       isnull(m2.materia_detalle,'LIBRE') tarde
from dia d
left join horario h1 on d.dia_id = h1.dia_id and h1.labo_id = 401 and h1.turno = 0
join materia m1 on h1.materia_id = m1.materia_id
left join horario h2 on d.dia_id = h2.dia_id and h2.labo_id = 401 and h2.turno = 1
join materia m2 on h2.materia_id = m2.materia_id
order by 1
```

**Respuesta: c) Se ejecuta sin errores pero no retorna lo pedido.** La opción marcada en la foto (d) es incorrecta.

- Los joins se evalúan de izquierda a derecha: `((dia LEFT JOIN h1) JOIN m1) …`. En un día sin materia a la mañana, el LEFT JOIN deja h1 en NULL. Después, el **INNER JOIN** con materia exige `h1.materia_id = m1.materia_id`, que con NULL es desconocido, y **elimina ese día**. Lo mismo pasa con la tarde (h2/m2).
- Resultado: solo aparecen los días con el laboratorio **ocupado en los dos turnos**. Nunca se muestra 'LIBRE', así que los ISNULL no tienen efecto. Además, `order by 1` ordena alfabéticamente por el nombre del día (Domingo, Jueves, Lunes…), no por el orden de la semana.
- No hay error de compilación ni de ejecución, por eso no son las opciones a ni b.
- **Corrección:** cambiar `join materia` por `left join materia` en los dos casos (u ordenar los joins entre paréntesis) y ordenar por `d.dia_id`.
- **Verificado en SQLite:** con Lunes ocupado en los dos turnos, Martes solo a la tarde y Miércoles libre, la consulta devuelve únicamente Lunes.

### 3.b) Implementar la restricción "una materia no puede estar asignada el mismo día en laboratorios diferentes", sin alterar la estructura

No se puede usar un constraint UNIQUE (materia_id, dia_id), porque cambiaría la estructura y además impediría que la materia tenga los dos turnos en el **mismo** laboratorio, que sí está permitido. Se resuelve con un **trigger** sobre Horario:

```sql
-- Motor: SQL Server
CREATE TRIGGER tr_materia_un_laboratorio_por_dia ON Horario
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN Horario h ON h.materia_id = i.materia_id
                             AND h.dia_id     = i.dia_id
                             AND h.labo_id   <> i.labo_id)
    BEGIN
        RAISERROR('La materia ya está asignada ese día en otro laboratorio', 16, 1);
        ROLLBACK TRANSACTION;
    END
END
```

- Es un trigger AFTER: las filas nuevas ya están en Horario. Así también detecta un INSERT de varias filas que, entre ellas, asigne la misma materia el mismo día en dos laboratorios.
- Cubre el INSERT y el UPDATE (cambio de laboratorio, día o materia). Para un DELETE no hace falta, porque borrar nunca viola la regla.
